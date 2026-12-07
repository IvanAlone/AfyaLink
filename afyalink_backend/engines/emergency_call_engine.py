import os
import uuid
from typing import Any

from livekit import api


class EmergencyCallEngine:
    """Creates LiveKit credentials and records fallback SOS payloads."""

    def create_triage_video_session(
        self,
        caller_id: str,
        caller_name: str,
        hospital_id: str,
        latitude: float,
        longitude: float,
        is_bystander_mode: bool = False,
        medical_summary: dict[str, Any] | None = None,
    ) -> dict[str, Any]:
        api_key = os.getenv("LIVEKIT_API_KEY")
        api_secret = os.getenv("LIVEKIT_API_SECRET")
        livekit_url = os.getenv("LIVEKIT_URL")
        if not api_key or not api_secret or not livekit_url:
            raise RuntimeError(
                "Set LIVEKIT_API_KEY, LIVEKIT_API_SECRET, and LIVEKIT_URL "
                "to enable live video triage."
            )

        room_name = f"sos-{uuid.uuid4().hex}"
        token = (
            api.AccessToken(api_key, api_secret)
            .with_identity(caller_id)
            .with_name(caller_name)
            .with_grants(
                api.VideoGrants(
                    room_join=True,
                    room=room_name,
                    can_publish=True,
                    can_subscribe=True,
                )
            )
            .to_jwt()
        )
        return {
            "livekit_url": livekit_url,
            "room_name": room_name,
            "token": token,
            "hospital_id": hospital_id,
            "location": {"latitude": latitude, "longitude": longitude},
            "is_bystander_mode": is_bystander_mode,
            "medical_summary": medical_summary,
        }

    @staticmethod
    def log_offline_sms_sos(
        sender_phone: str,
        raw_sms_text: str,
        latitude: float,
        longitude: float,
    ) -> dict[str, Any]:
        return {
            "received": True,
            "incident_id": str(uuid.uuid4()),
            "channel": "OFFLINE_SMS",
            "sender_phone": sender_phone,
            "raw_sms_text": raw_sms_text,
            "latitude": latitude,
            "longitude": longitude,
        }
