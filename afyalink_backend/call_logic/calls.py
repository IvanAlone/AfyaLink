import os
import uuid
from typing import List

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, field_validator
from livekit import api

app = FastAPI(title="Medical Emergency Dispatch API")

# Replace with your LiveKit Cloud or self-hosted credentials
LIVEKIT_API_KEY = os.getenv("LIVEKIT_API_KEY", "devkey")
LIVEKIT_API_SECRET = os.getenv("LIVEKIT_API_SECRET", "secret")
LIVEKIT_URL = os.getenv("LIVEKIT_URL", "wss://your-livekit-server.livekit.cloud")

# In-memory database for demonstration (Replace with PostgreSQL in production)
hospitals_db = {}


class HospitalCreate(BaseModel):
    name: str
    latitude: float
    longitude: float
    toll_free_lines: List[str]

    @field_validator("toll_free_lines")
    @classmethod
    def check_minimum_three_lines(cls, lines: List[str]) -> List[str]:
        cleaned = [line.strip() for line in lines if line.strip()]
        if len(cleaned) < 3:
            raise ValueError(
                "Every hospital must register at least 3 toll-free call lines."
            )
        return cleaned


class EmergencyRequest(BaseModel):
    patient_id: str
    patient_name: str
    hospital_id: str

@app.post("/hospitals/register")
def register_hospital(hospital: HospitalCreate):
    hospital_id = f"hosp_{uuid.uuid4().hex[:8]}"
    hospitals_db[hospital_id] = hospital.model_dump()
    return {
        "status": "approved",
        "hospital_id": hospital_id,
        "message": (
            f"{hospital.name} registered with "
            f"{len(hospital.toll_free_lines)} free lines."
        ),
    }


@app.get("/hospitals/{hospital_id}/offline-lines")
def get_offline_lines(hospital_id: str):
    hospital = hospitals_db.get(hospital_id)
    if not hospital:
        raise HTTPException(status_code=404, detail="Hospital not found")
    return {"hospital_name": hospital["name"], "toll_free_lines": hospital["toll_free_lines"]}

@app.post("/emergency/start")
def start_emergency_call(req: EmergencyRequest):
    hospital = hospitals_db.get(req.hospital_id)
    if not hospital:
        raise HTTPException(status_code=404, detail="Hospital not found")

    # 1. Create a completely unique room ID so calls never collide
    room_name = f"emerg-{uuid.uuid4()}"

    # 2. Generate a signed JWT token specifically for this patient & room
    token = (
        api.AccessToken(LIVEKIT_API_KEY, LIVEKIT_API_SECRET)
        .with_identity(req.patient_id)
        .with_name(req.patient_name)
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

    # NOTE: Here you would also trigger Firebase Cloud Messaging (FCM)
    # to wake up on-call doctors at `req.hospital_id` with `room_name`.

    return {
        "livekit_url": LIVEKIT_URL,
        "room_name": room_name,
        "token": token,
        "fallback_lines": hospital["toll_free_lines"],
    }
