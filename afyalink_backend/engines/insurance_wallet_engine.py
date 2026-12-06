import uuid
from datetime import datetime, timezone, timedelta
from typing import Dict
from engines.map_facility_engine import MapFacilityEngine


class InsuranceWalletEngine:
    """Manages UGX 5,000/month micro-insurance policies, benefit pools, and rider payouts."""

    MONTHLY_PREMIUM_UGX = 5000
    DEFAULT_TRANSPORT_POOL_UGX = 150000
    DEFAULT_MONTHLY_STUDENT_VISITS = 2

    def activate_or_renew_subscription(
        self,
        user_id: str,
        momo_network: str,  # "MTN_MOMO" or "AIRTEL_MONEY"
        phone_number: str,
        transaction_ref: str,
    ) -> Dict:
        now = datetime.now(timezone.utc)
        expires_at = now + timedelta(days=30)

        return {
            "policy_id": f"POL-{uuid.uuid4().hex[:8].upper()}",
            "user_id": user_id,
            "premium_paid_ugx": self.MONTHLY_PREMIUM_UGX,
            "payment_channel": momo_network,
            "phone_number": phone_number,
            "transaction_ref": transaction_ref,
            "status": "ACTIVE",
            "benefits_remaining": {
                "free_student_visits": self.DEFAULT_MONTHLY_STUDENT_VISITS,
                "transport_cover_ugx": self.DEFAULT_TRANSPORT_POOL_UGX,
                "licensed_clinician_discount_pct": 25,
            },
            "activated_at": now.isoformat(),
            "expires_at": expires_at.isoformat(),
        }

    def settle_emergency_transport_payout(
        self,
        policy: Dict,
        incident_id: str,
        transporter_id: str,
        trip_fare_ugx: int,
        rider_lat: float,
        rider_lon: float,
        hospital_lat: float,
        hospital_lon: float,
        submitted_handover_pin: str,
        expected_handover_pin: str,
    ) -> Dict:
        """Unlocks rider payout only if GPS is within 150m of hospital AND triage PIN matches."""
        if policy.get("status") != "ACTIVE":
            return {"settled": False, "reason": "Patient micro-insurance policy is inactive."}

        # 1. Verify Hospital Geofence (within 0.15 km / 150 meters)
        distance_to_hospital_km = MapFacilityEngine.calculate_distance_km(
            rider_lat, rider_lon, hospital_lat, hospital_lon
        )
        if distance_to_hospital_km > 0.15:
            return {
                "settled": False,
                "reason": f"Geofence failed: Transporter is {distance_to_hospital_km} km from hospital.",
            }

        # 2. Verify Hospital Triage Handover PIN
        if submitted_handover_pin != expected_handover_pin:
            return {"settled": False, "reason": "Invalid Hospital Triage Handover PIN."}

        # 3. Deduct from Insurance Transport Pool
        available_cover = policy["benefits_remaining"]["transport_cover_ugx"]
        covered_amount = min(trip_fare_ugx, available_cover)
        policy["benefits_remaining"]["transport_cover_ugx"] -= covered_amount

        return {
            "settled": True,
            "settlement_id": f"SET-{uuid.uuid4().hex[:8].upper()}",
            "incident_id": incident_id,
            "transporter_id": transporter_id,
            "paid_from_insurance_ugx": covered_amount,
            "remaining_policy_cover_ugx": policy["benefits_remaining"]["transport_cover_ugx"],
            "settled_at": datetime.now(timezone.utc).isoformat(),
        }
