import uuid
import enum
from datetime import datetime, timezone
from sqlalchemy import (
    String,
    Integer,
    Float,
    Boolean,
    DateTime,
    ForeignKey,
    Enum,
    Text,
    JSON,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship
from geoalchemy2 import Geography
from database.connections import Base


def utcnow():
    return datetime.now(timezone.utc)


# --- ENUMS ---

class UserRole(str, enum.Enum):
    CONSUMER = "consumer"
    CLINICAL_PROVIDER = "clinical_provider"
    TRANSPORTER = "transporter"
    FACILITY_STAFF = "facility_staff"
    ADMIN_L1 = "admin_l1"
    ADMIN_L2 = "admin_l2"
    ADMIN_SUPER = "admin_super"


class KycLevel(str, enum.Enum):
    LEVEL_1_BASIC = "level_1_basic"        # Phone OTP + Emergency ID (SOS & Map access)
    LEVEL_2_CERTIFIED = "level_2_certified"  # NIN / Student ID + Selfie (Home Care & Insurance)


class ProviderTier(str, enum.Enum):
    LICENSED_GRADUATE = "licensed_graduate"  # Active APL (UMDPC/UNMC/AHPC)
    MEDICAL_STUDENT = "medical_student"      # Supervised University Student


class FacilityType(str, enum.Enum):
    EMERGENCY_HOSPITAL = "emergency_hospital"
    CLINIC = "clinic"
    MEDICAL_SHOP = "medical_shop"


# --- 1. USERS & PROGRESSIVE KYC ---

class User(Base):
    __tablename__ = "users"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=lambda: str(uuid.uuid4())
    )
    full_name: Mapped[str] = mapped_column(String(120), nullable=False)
    phone_number: Mapped[str | None] = mapped_column(
        String(20), unique=True, index=True, nullable=True
    )
    role: Mapped[UserRole] = mapped_column(Enum(UserRole), default=UserRole.CONSUMER)
    kyc_level: Mapped[KycLevel] = mapped_column(Enum(KycLevel), default=KycLevel.LEVEL_1_BASIC)

    # Optional context tag (e.g., boda_rider, commercial_driver, student, household_parent)
    consumer_category: Mapped[str | None] = mapped_column(String(50), nullable=True)
    nin_or_student_id: Mapped[str | None] = mapped_column(String(50), nullable=True)
    selfie_url: Mapped[str | None] = mapped_column(Text, nullable=True)
    extra_metadata: Mapped[dict | None] = mapped_column(JSON, nullable=True)

    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)

    # Relationships
    medical_folder: Mapped["MedicalFolder"] = relationship(back_populates="owner", uselist=False)
    insurance_policy: Mapped["MicroInsurancePolicy"] = relationship(back_populates="holder", uselist=False)


# --- 2. PRIVATE BIOMETRIC/PIN MEDICAL FOLDER & AUDIT LOGS ---

class MedicalFolder(Base):
    __tablename__ = "medical_folders"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=lambda: str(uuid.uuid4())
    )
    user_id: Mapped[str] = mapped_column(ForeignKey("users.id"), unique=True, nullable=False)
    pin_hash: Mapped[str] = mapped_column(String(128), nullable=False)
    pin_salt: Mapped[str] = mapped_column(String(64), nullable=False)

    blood_group: Mapped[str | None] = mapped_column(String(10), nullable=True)
    allergies: Mapped[list] = mapped_column(JSON, default=list)
    chronic_conditions: Mapped[list] = mapped_column(JSON, default=list)
    ice_contacts: Mapped[list] = mapped_column(JSON, default=list)  # Next-of-Kin contacts

    owner: Mapped["User"] = relationship(back_populates="medical_folder")
    dependents: Mapped[list["DependentProfile"]] = relationship(back_populates="folder")


class DependentProfile(Base):
    __tablename__ = "dependent_profiles"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=lambda: str(uuid.uuid4())
    )
    folder_id: Mapped[str] = mapped_column(ForeignKey("medical_folders.id"), nullable=False)
    full_name: Mapped[str] = mapped_column(String(120), nullable=False)
    relationship_label: Mapped[str] = mapped_column(String(50), nullable=False)  # Child, Elderly Parent
    blood_group: Mapped[str | None] = mapped_column(String(10), nullable=True)
    allergies: Mapped[list] = mapped_column(JSON, default=list)
    chronic_conditions: Mapped[list] = mapped_column(JSON, default=list)

    folder: Mapped["MedicalFolder"] = relationship(back_populates="dependents")


class FolderAccessAudit(Base):
    __tablename__ = "folder_access_audits"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    folder_id: Mapped[str] = mapped_column(ForeignKey("medical_folders.id"), nullable=False)
    clinician_id: Mapped[str] = mapped_column(ForeignKey("users.id"), nullable=False)
    context_reference_id: Mapped[str] = mapped_column(String(64), nullable=False)  # Booking ID or Incident ID
    accessed_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


# --- 3. DISTRIBUTED HEALTH CENTRES, HOSPITALS & MEDICAL SHOPS (POSTGIS) ---

class HealthFacility(Base):
    __tablename__ = "health_facilities"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    name: Mapped[str] = mapped_column(String(150), nullable=False)
    facility_type: Mapped[FacilityType] = mapped_column(Enum(FacilityType), nullable=False)
    address: Mapped[str] = mapped_column(String(255), nullable=False)
    latitude: Mapped[float] = mapped_column(Float, nullable=False)
    longitude: Mapped[float] = mapped_column(Float, nullable=False)
    location = mapped_column(Geography(geometry_type="POINT", srid=4326), nullable=False)

    is_open_24_hours: Mapped[bool] = mapped_column(Boolean, default=False)
    has_live_triage_desk: Mapped[bool] = mapped_column(Boolean, default=False)
    has_available_beds: Mapped[bool] = mapped_column(Boolean, default=True)
    is_verified: Mapped[bool] = mapped_column(Boolean, default=False)
    emergency_contact_numbers: Mapped[list[str]] = mapped_column(
        JSON, default=list, nullable=False
    )


# --- 4. CLINICAL PROVIDERS (LICENSED GRADUATES & PART-TIME STUDENTS) ---

class ClinicalProviderProfile(Base):
    __tablename__ = "clinical_provider_profiles"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id: Mapped[str] = mapped_column(ForeignKey("users.id"), unique=True, nullable=False)
    tier: Mapped[ProviderTier] = mapped_column(Enum(ProviderTier), nullable=False)

    qualification_title: Mapped[str] = mapped_column(String(120), nullable=False)
    license_or_student_number: Mapped[str] = mapped_column(String(80), nullable=False)
    supervisor_clinician_id: Mapped[str | None] = mapped_column(ForeignKey("users.id"), nullable=True)
    hourly_rate_ugx: Mapped[int] = mapped_column(Integer, nullable=False)
    allowed_services: Mapped[list] = mapped_column(JSON, default=list)

    is_verified_by_admin: Mapped[bool] = mapped_column(Boolean, default=False)
    is_available_now: Mapped[bool] = mapped_column(Boolean, default=False)
    rating: Mapped[float] = mapped_column(Float, default=5.0)


# --- 5. VETTED EMERGENCY TRANSPORTERS (BODA RIDERS & DRIVERS) ---

class TransporterProfile(Base):
    __tablename__ = "transporter_profiles"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id: Mapped[str] = mapped_column(ForeignKey("users.id"), unique=True, nullable=False)
    vehicle_type: Mapped[str] = mapped_column(String(30), nullable=False)  # boda, car, taxi, ambulance
    plate_number: Mapped[str] = mapped_column(String(20), unique=True, nullable=False)
    driving_permit_no: Mapped[str] = mapped_column(String(40), nullable=False)
    education_cert_url: Mapped[str] = mapped_column(Text, nullable=False)  # Min O-Level / UCE proof
    passed_first_aid_quiz: Mapped[bool] = mapped_column(Boolean, default=False)

    is_verified_by_admin: Mapped[bool] = mapped_column(Boolean, default=False)
    is_available_for_dispatch: Mapped[bool] = mapped_column(Boolean, default=False)
    current_lat: Mapped[float | None] = mapped_column(Float, nullable=True)
    current_lon: Mapped[float | None] = mapped_column(Float, nullable=True)


# --- 6. HOME-CARE BOOKINGS & PIN ESCROW ---

class HomeCareBooking(Base):
    __tablename__ = "home_care_bookings"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    patient_id: Mapped[str] = mapped_column(ForeignKey("users.id"), nullable=False)
    provider_id: Mapped[str] = mapped_column(ForeignKey("users.id"), nullable=False)

    visit_lat: Mapped[float] = mapped_column(Float, nullable=False)
    visit_lon: Mapped[float] = mapped_column(Float, nullable=False)
    landmark_directions: Mapped[str] = mapped_column(Text, nullable=False)

    estimated_hours: Mapped[int] = mapped_column(Integer, default=1)
    escrow_amount_ugx: Mapped[int] = mapped_column(Integer, nullable=False)
    start_pin: Mapped[str] = mapped_column(String(4), nullable=False)
    end_pin: Mapped[str] = mapped_column(String(4), nullable=False)

    status: Mapped[str] = mapped_column(String(40), default="ESCROW_HELD")
    started_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


# --- 7. EMERGENCY SOS, LIVE VIDEO TRIAGE & DISPATCH ---

class EmergencyIncident(Base):
    __tablename__ = "emergency_incidents"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    caller_id: Mapped[str] = mapped_column(ForeignKey("users.id"), nullable=False)
    assigned_hospital_id: Mapped[str | None] = mapped_column(ForeignKey("health_facilities.id"), nullable=True)
    assigned_transporter_id: Mapped[str | None] = mapped_column(ForeignKey("users.id"), nullable=True)
    assigned_medic_id: Mapped[str | None] = mapped_column(ForeignKey("users.id"), nullable=True)

    channel: Mapped[str] = mapped_column(
        String(30), default="ONLINE_VIDEO_TRIAGE"
    )  # or OFFLINE_SMS
    livekit_room_name: Mapped[str | None] = mapped_column(String(100), nullable=True)
    is_bystander_mode: Mapped[bool] = mapped_column(Boolean, default=False)
    incident_lat: Mapped[float] = mapped_column(Float, nullable=False)
    incident_lon: Mapped[float] = mapped_column(Float, nullable=False)
    hospital_handover_pin: Mapped[str] = mapped_column(String(4), nullable=False)
    status: Mapped[str] = mapped_column(String(40), default="TRIAGE_ACTIVE")
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)

# --- 8. UGX 5,000/MONTH MICRO-INSURANCE & MOMO LEDGER ---

class MicroInsurancePolicy(Base):
    __tablename__ = "micro_insurance_policies"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=lambda: str(uuid.uuid4())
    )
    user_id: Mapped[str] = mapped_column(
        ForeignKey("users.id"), unique=True, nullable=False
    )
    status: Mapped[str] = mapped_column(String(20), default="ACTIVE")
    free_student_visits_left: Mapped[int] = mapped_column(Integer, default=2)
    transport_cover_remaining_ugx: Mapped[int] = mapped_column(
        Integer, default=150000
    )
    clinician_discount_pct: Mapped[int] = mapped_column(Integer, default=25)
    last_momo_ref: Mapped[str | None] = mapped_column(String(80), nullable=True)
    expires_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False
    )
    holder: Mapped["User"] = relationship(back_populates="insurance_policy")
