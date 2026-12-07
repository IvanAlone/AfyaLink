from math import asin, cos, radians, sin, sqrt
from typing import Any


class MapFacilityEngine:
    """Filters facilities and calculates straight-line distances in kilometres."""

    EARTH_RADIUS_KM = 6371.0

    @classmethod
    def calculate_distance_km(
        cls, start_lat: float, start_lon: float, end_lat: float, end_lon: float
    ) -> float:
        lat_delta = radians(end_lat - start_lat)
        lon_delta = radians(end_lon - start_lon)
        haversine = (
            sin(lat_delta / 2) ** 2
            + cos(radians(start_lat))
            * cos(radians(end_lat))
            * sin(lon_delta / 2) ** 2
        )
        return 2 * cls.EARTH_RADIUS_KM * asin(sqrt(haversine))

    @classmethod
    def get_nearby_facilities(
        cls,
        user_lat: float,
        user_lon: float,
        facilities: list[dict[str, Any]],
        facility_type: str | None = None,
        radius_km: float = 15.0,
    ) -> list[dict[str, Any]]:
        nearby = []
        for facility in facilities:
            if facility_type and facility["type"] != facility_type:
                continue
            distance = cls.calculate_distance_km(
                user_lat,
                user_lon,
                facility["latitude"],
                facility["longitude"],
            )
            if distance <= radius_km:
                nearby.append({**facility, "distance_km": round(distance, 2)})
        return sorted(nearby, key=lambda item: item["distance_km"])

    @classmethod
    def find_nearest_triage_hospital(
        cls, user_lat: float, user_lon: float, facilities: list[dict[str, Any]]
    ) -> dict[str, Any] | None:
        candidates = [
            facility
            for facility in facilities
            if facility.get("type") == "emergency_hospital"
            and facility.get("has_live_triage_desk")
        ]
        nearby = cls.get_nearby_facilities(
            user_lat, user_lon, candidates, radius_km=float("inf")
        )
        return nearby[0] if nearby else None
