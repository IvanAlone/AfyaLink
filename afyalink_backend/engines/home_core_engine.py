import hmac
import secrets
import uuid
from datetime import datetime, timezone
from typing import Dict, List


class HomeCareEngine:
    """Handles symptom screening, two-tier provider rules, escrow math, and Start/End PINs."""

    @staticmethod
    def evaluate_symptom_triage(
        is_unconscious_or_confused: bool,
        has_chest_pain_or_breathing_issue: bool,
        has_heavy_bleeding_or_trauma: bool,
    ) -> Dict:
        has_red_flag = (
            is_unconscious_or_confused
            or has_chest_pain_or_breathing_issue
            or has_heavy_bleeding_or_trauma
        )
        if has_red_flag:
            return {
                "safe_for_home_care": False,
                "action": "REDIRECT_TO_SOS",
                "message": "Critical red-flag symptoms detected. Immediate hospital video triage required.",
            }
        return {
            "safe_for_home_care": True,
            "action": "ALLOW_BOOKING",
            "message": "Safe for scheduled home care.",
        }

    @staticmethod
    def _generate_4_digit_pin() -> str:
        return f"{secrets.randbelow(9000) + 1000}"

    def create_home_care_booking(
        self,
        patient_id: str,
        provider_id: str,
        provider_tier: str,  # "licensed_graduate" or "medical_student"
        hourly_rate_ugx: int,
        estimated_hours: int,
        home_lat: float,
        home_lon: float,
        landmark_directions: str,
        has_active_micro_plan: bool = False,
        remaining_free_student_visits: int = 0,
    ) -> Dict:
        subtotal = hourly_rate_ugx * estimated_hours
        discount_ugx = 0

        # Apply UGX 5,000/month micro-plan benefits
        if has_active_micro_plan:
            if provider_tier == "medical_student" and remaining_free_student_visits > 0:
                discount_ugx = subtotal  # 100% covered student check-up
            elif provider_tier == "licensed_graduate":
                discount_ugx = int(subtotal * 0.25)  # 25% licensed clinician subsidy

        escrow_due_ugx = max(0, subtotal - discount_ugx)
        booking_id = f"BK-{uuid.uuid4().hex[:8].upper()}"

        return {
            "booking_id": booking_id,
            "patient_id": patient_id,
            "provider_id": provider_id,
            "provider_tier": provider_tier,
            "location": {
                "lat": home_lat,
                "lon": home_lon,
                "landmark": landmark_directions,
            },
            "billing": {
                "subtotal_ugx": subtotal,
                "micro_plan_discount_ugx": discount_ugx,
                "escrow_held_ugx": escrow_due_ugx,
            },
            "security_pins": {
                "start_pin": self._generate_4_digit_pin(),
                "end_pin": self._generate_4_digit_pin(),
            },
            "status": "ESCROW_HELD_AWAITING_ARRIVAL",
            "created_at": datetime.now(timezone.utc).isoformat(),
        }

    def verify_session_pin(
        self, booking: Dict, submitted_pin: str, stage: str
    ) -> Dict:
        """Validates Start PIN (starts hourly clock) or End PIN (releases escrow)."""
        if stage == "START":
            if booking.get("status") != "ESCROW_HELD":
                return {"verified": False, "error": "This visit cannot be started."}
            if not hmac.compare_digest(
                submitted_pin, booking["security_pins"]["start_pin"]
            ):
                return {"verified": False, "error": "Invalid Start PIN."}
            booking["status"] = "SESSION_IN_PROGRESS"
            booking["started_at"] = datetime.now(timezone.utc).isoformat()
            return {"verified": True, "status": booking["status"]}

        if stage == "END":
            if booking.get("status") != "SESSION_IN_PROGRESS":
                return {"verified": False, "error": "This visit is not in progress."}
            if not hmac.compare_digest(
                submitted_pin, booking["security_pins"]["end_pin"]
            ):
                return {"verified": False, "error": "Invalid End PIN."}
            booking["status"] = "COMPLETED_ESCROW_RELEASED"
            booking["completed_at"] = datetime.now(timezone.utc).isoformat()
            return {
                "verified": True,
                "status": booking["status"],
                "payout_released_ugx": booking["billing"]["escrow_held_ugx"],
            }

        return {"verified": False, "error": "Invalid stage parameter."}
