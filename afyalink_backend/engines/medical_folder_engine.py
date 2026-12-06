import hashlib
import uuid
from datetime import datetime, timezone
from typing import Dict, List, Optional


class MedicalFolderEngine:
    """Handles encrypted folder PIN checks, dependent sub-profiles, and access audit logs."""

    @staticmethod
    def hash_folder_pin(raw_pin: str, salt: str) -> str:
        return hashlib.sha256(f"{salt}:{raw_pin}".encode()).hexdigest()

    def verify_folder_access(
        self, submitted_pin: str, stored_hash: str, salt: str
    ) -> bool:
        return self.hash_folder_pin(submitted_pin, salt) == stored_hash

    def add_dependent_profile(
        self,
        primary_user_id: str,
        full_name: str,
        relationship: str,  # e.g., "Child", "Elderly Parent"
        blood_group: str,
        allergies: List[str],
        chronic_conditions: List[str],
    ) -> Dict:
        return {
            "profile_id": f"DEP-{uuid.uuid4().hex[:6].upper()}",
            "primary_user_id": primary_user_id,
            "full_name": full_name,
            "relationship": relationship,
            "blood_group": blood_group,
            "allergies": allergies,
            "chronic_conditions": chronic_conditions,
            "created_at": datetime.now(timezone.utc).isoformat(),
        }

    def log_clinician_folder_view(
        self,
        patient_id: str,
        clinician_id: str,
        active_booking_id: Optional[str],
        active_incident_id: Optional[str],
    ) -> Dict:
        """Enforces time-bound, purpose-driven access auditing."""
        if not active_booking_id and not active_incident_id:
            raise PermissionError(
                "Clinicians can only access a medical folder during an active visit or SOS incident."
            )

        return {
            "audit_id": f"AUD-{uuid.uuid4().hex[:8].upper()}",
            "patient_id": patient_id,
            "clinician_id": clinician_id,
            "context_id": active_booking_id or active_incident_id,
            "accessed_at": datetime.now(timezone.utc).isoformat(),
        }
