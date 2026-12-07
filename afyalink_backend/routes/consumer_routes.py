import random
from datetime import datetime, timezone
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from database.connections import get_db
from database.modals import (
    HealthFacility,
    HomeCareBooking,
    EmergencyIncident,
    FacilityType,
    MicroInsurancePolicy,
    MedicalFolder,
    DependentProfile,
    User,
)
from engines.map_facility_engine import MapFacilityEngine
from engines.emergency_call_engine import EmergencyCallEngine
from engines.home_core_engine import HomeCareEngine
from engines.medical_folder_engine import MedicalFolderEngine
from engines.insurance_wallet_engine import InsuranceWalletEngine

router = APIRouter(prefix="/api/v1/consumer", tags=["Consumer"])

map_engine = MapFacilityEngine()
emergency_engine = EmergencyCallEngine()
home_care_engine = HomeCareEngine()
folder_engine = MedicalFolderEngine()
wallet_engine = InsuranceWalletEngine()


# --- REQUEST SCHEMAS ---

class SosVideoRequest(BaseModel):
    caller_id: Optional[str] = None
    caller_name: str = "AfyaLink caller"
    latitude: float
    longitude: float
    is_bystander_mode: bool = False
    medical_summary: Optional[dict] = None


class OfflineSmsSosRequest(BaseModel):
    sender_phone: str
    raw_sms_text: str
    latitude: float
    longitude: float


class SymptomCheckRequest(BaseModel):
    is_unconscious_or_confused: bool
    has_chest_pain_or_breathing_issue: bool
    has_heavy_bleeding_or_trauma: bool


class CreateBookingRequest(BaseModel):
    patient_id: str
    provider_id: str
    provider_tier: str  # "licensed_graduate" or "medical_student"
    hourly_rate_ugx: int
    estimated_hours: int
    home_lat: float
    home_lon: float
    landmark_directions: str
    apply_micro_plan: bool = True


class VerifyPinRequest(BaseModel):
    booking_id: str
    submitted_pin: str
    stage: str  # "START" or "END"


class FolderUnlockRequest(BaseModel):
    user_id: str
    submitted_pin: str


class RenewInsuranceRequest(BaseModel):
    user_id: str
    momo_network: str  # "MTN_MOMO" or "AIRTEL_MONEY"
    phone_number: str
    transaction_ref: str


# --- 1. UNIFIED MAP & NEAREST FACILITIES ---

@router.get("/facilities/nearby")
async def get_nearby_facilities(
    lat: float,
    lon: float,
    facility_type: Optional[str] = None,
    radius_km: float = 15.0,
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(select(HealthFacility))
    rows = result.scalars().all()

    facilities_data = [
        {
            "id": f.id,
            "name": f.name,
            "type": f.facility_type.value,
            "address": f.address,
            "latitude": f.latitude,
            "longitude": f.longitude,
            "is_open_24_hours": f.is_open_24_hours,
            "has_live_triage_desk": f.has_live_triage_desk,
            "has_available_beds": f.has_available_beds,
        }
        for f in rows
    ]

    return map_engine.get_nearby_facilities(
        user_lat=lat,
        user_lon=lon,
        facilities=facilities_data,
        facility_type=facility_type,
        radius_km=radius_km,
    )


@router.get("/emergency/fallback-facilities")
async def get_emergency_fallback_facilities(db: AsyncSession = Depends(get_db)):
    """Public contact list for phones to cache before an SOS loses data access."""
    result = await db.execute(
        select(HealthFacility).where(
            HealthFacility.is_verified.is_(True),
            HealthFacility.facility_type.in_(
                [FacilityType.EMERGENCY_HOSPITAL, FacilityType.CLINIC]
            ),
        )
    )
    facilities = result.scalars().all()
    return [
        {
            "id": facility.id,
            "name": facility.name,
            "address": facility.address,
            "latitude": facility.latitude,
            "longitude": facility.longitude,
            "phone_numbers": facility.emergency_contact_numbers,
        }
        for facility in facilities
        if facility.emergency_contact_numbers
    ]


# --- 2. EMERGENCY SOS: LIVE VIDEO TRIAGE & OFFLINE SMS FALLBACK ---

@router.post("/emergency/sos/video")
async def trigger_live_video_sos(
    payload: SosVideoRequest, db: AsyncSession = Depends(get_db)
):
    caller_id = payload.caller_id
    if caller_id:
        caller_result = await db.execute(select(User).where(User.id == caller_id))
        if caller_result.scalar_one_or_none() is None:
            raise HTTPException(status_code=404, detail="Caller account not found")
    else:
        caller = User(full_name=payload.caller_name)
        db.add(caller)
        await db.flush()
        caller_id = caller.id

    result = await db.execute(select(HealthFacility))
    rows = result.scalars().all()

    facilities_data = [
        {
            "id": f.id,
            "name": f.name,
            "type": f.facility_type.value,
            "latitude": f.latitude,
            "longitude": f.longitude,
            "has_live_triage_desk": f.has_live_triage_desk,
        }
        for f in rows
    ]

    nearest = map_engine.find_nearest_triage_hospital(
        payload.latitude, payload.longitude, facilities_data
    )
    hospital_id = nearest["id"] if nearest else "unassigned_triage_pool"

    try:
        session = emergency_engine.create_triage_video_session(
            caller_id=caller_id,
            caller_name=payload.caller_name,
            hospital_id=hospital_id,
            latitude=payload.latitude,
            longitude=payload.longitude,
            is_bystander_mode=payload.is_bystander_mode,
            medical_summary=payload.medical_summary,
        )
    except RuntimeError as error:
        raise HTTPException(status_code=503, detail=str(error)) from error

    incident = EmergencyIncident(
        caller_id=caller_id,
        assigned_hospital_id=nearest["id"] if nearest else None,
        channel="ONLINE_VIDEO_TRIAGE",
        livekit_room_name=session["room_name"],
        is_bystander_mode=payload.is_bystander_mode,
        incident_lat=payload.latitude,
        incident_lon=payload.longitude,
        hospital_handover_pin=f"{random.randint(1000, 9999)}",
    )
    db.add(incident)
    await db.commit()

    session["db_incident_id"] = incident.id
    session["nearest_hospital"] = nearest
    return session


@router.post("/emergency/sos/offline-sms")
async def receive_offline_sms_sos(payload: OfflineSmsSosRequest):
    return emergency_engine.log_offline_sms_sos(
        sender_phone=payload.sender_phone,
        raw_sms_text=payload.raw_sms_text,
        latitude=payload.latitude,
        longitude=payload.longitude,
    )


# --- 3. HOME-CARE BOOKING & START/END PIN VERIFICATION ---

@router.post("/home-care/symptom-check")
async def check_home_care_symptoms(payload: SymptomCheckRequest):
    return home_care_engine.evaluate_symptom_triage(
        is_unconscious_or_confused=payload.is_unconscious_or_confused,
        has_chest_pain_or_breathing_issue=payload.has_chest_pain_or_breathing_issue,
        has_heavy_bleeding_or_trauma=payload.has_heavy_bleeding_or_trauma,
    )


@router.post("/home-care/book")
async def create_booking(
    payload: CreateBookingRequest, db: AsyncSession = Depends(get_db)
):
    policy_res = await db.execute(
        select(MicroInsurancePolicy).where(
            MicroInsurancePolicy.user_id == payload.patient_id
        )
    )
    policy = policy_res.scalar_one_or_none()

    has_active_plan = (
        payload.apply_micro_plan
        and policy is not None
        and policy.status == "ACTIVE"
        and policy.expires_at > datetime.now(timezone.utc)
    )
    free_visits = policy.free_student_visits_left if policy else 0

    booking_data = home_care_engine.create_home_care_booking(
        patient_id=payload.patient_id,
        provider_id=payload.provider_id,
        provider_tier=payload.provider_tier,
        hourly_rate_ugx=payload.hourly_rate_ugx,
        estimated_hours=payload.estimated_hours,
        home_lat=payload.home_lat,
        home_lon=payload.home_lon,
        landmark_directions=payload.landmark_directions,
        has_active_micro_plan=has_active_plan,
        remaining_free_student_visits=free_visits,
    )

    db_booking = HomeCareBooking(
        patient_id=payload.patient_id,
        provider_id=payload.provider_id,
        visit_lat=payload.home_lat,
        visit_lon=payload.home_lon,
        landmark_directions=payload.landmark_directions,
        estimated_hours=payload.estimated_hours,
        escrow_amount_ugx=booking_data["billing"]["escrow_held_ugx"],
        start_pin=booking_data["security_pins"]["start_pin"],
        end_pin=booking_data["security_pins"]["end_pin"],
    )
    db.add(db_booking)
    if (
        has_active_plan
        and payload.provider_tier == "medical_student"
        and free_visits > 0
    ):
        policy.free_student_visits_left -= 1
    await db.commit()

    booking_data["db_booking_id"] = db_booking.id
    return booking_data


@router.post("/home-care/verify-pin")
async def verify_booking_pin(
    payload: VerifyPinRequest, db: AsyncSession = Depends(get_db)
):
    res = await db.execute(
        select(HomeCareBooking).where(HomeCareBooking.id == payload.booking_id)
    )
    db_booking = res.scalar_one_or_none()
    if not db_booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    booking_dict = {
        "billing": {"escrow_held_ugx": db_booking.escrow_amount_ugx},
        "security_pins": {
            "start_pin": db_booking.start_pin,
            "end_pin": db_booking.end_pin,
        },
        "status": db_booking.status,
    }

    outcome = home_care_engine.verify_session_pin(
        booking=booking_dict,
        submitted_pin=payload.submitted_pin,
        stage=payload.stage,
    )
    if not outcome.get("verified"):
        raise HTTPException(status_code=400, detail=outcome.get("error"))

    db_booking.status = outcome["status"]
    if payload.stage == "START":
        db_booking.started_at = datetime.now(timezone.utc)
    elif payload.stage == "END":
        db_booking.completed_at = datetime.now(timezone.utc)
    await db.commit()
    return outcome


# --- 4. PRIVATE MEDICAL FOLDER UNLOCK ---

@router.post("/medical-folder/unlock")
async def unlock_medical_folder(
    payload: FolderUnlockRequest, db: AsyncSession = Depends(get_db)
):
    res = await db.execute(
        select(MedicalFolder).where(MedicalFolder.user_id == payload.user_id)
    )
    folder = res.scalar_one_or_none()
    if not folder:
        raise HTTPException(status_code=404, detail="Medical folder not found")

    if not folder_engine.verify_folder_access(
        payload.submitted_pin, folder.pin_hash, folder.pin_salt
    ):
        raise HTTPException(status_code=401, detail="Invalid Folder PIN")

    deps_res = await db.execute(
        select(DependentProfile).where(DependentProfile.folder_id == folder.id)
    )
    dependents = deps_res.scalars().all()

    return {
        "unlocked": True,
        "blood_group": folder.blood_group,
        "allergies": folder.allergies,
        "chronic_conditions": folder.chronic_conditions,
        "ice_contacts": folder.ice_contacts,
        "dependents": [
            {
                "id": d.id,
                "full_name": d.full_name,
                "relationship": d.relationship_label,
                "blood_group": d.blood_group,
                "allergies": d.allergies,
                "chronic_conditions": d.chronic_conditions,
            }
            for d in dependents
        ],
    }


# --- 5. UGX 5,000 MICRO-INSURANCE WALLET RENEWAL ---

@router.post("/insurance/renew")
async def renew_micro_insurance(
    payload: RenewInsuranceRequest, db: AsyncSession = Depends(get_db)
):
    policy_data = wallet_engine.activate_or_renew_subscription(
        user_id=payload.user_id,
        momo_network=payload.momo_network,
        phone_number=payload.phone_number,
        transaction_ref=payload.transaction_ref,
    )
    result = await db.execute(
        select(MicroInsurancePolicy).where(
            MicroInsurancePolicy.user_id == payload.user_id
        )
    )
    existing = result.scalar_one_or_none()
    expires_at = datetime.fromisoformat(policy_data["expires_at"])

    if existing:
        existing.status = "ACTIVE"
        existing.free_student_visits_left = 2
        existing.transport_cover_remaining_ugx = 150000
        existing.last_momo_ref = payload.transaction_ref
        existing.expires_at = expires_at
    else:
        db.add(
            MicroInsurancePolicy(
                user_id=payload.user_id,
                status="ACTIVE",
                free_student_visits_left=2,
                transport_cover_remaining_ugx=150000,
                last_momo_ref=payload.transaction_ref,
                expires_at=expires_at,
            )
        )

    await db.commit()
    return policy_data
