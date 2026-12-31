"""Shared domain models for GeoIP extraction."""

from __future__ import annotations

from dataclasses import dataclass
from enum import StrEnum
from typing import (
    TYPE_CHECKING,
    Protocol,
)

if TYPE_CHECKING:
    import ipaddress


@dataclass(frozen=True)
class GeoRecord:
    """Normalized GeoIP record used across providers, rules, and renderers."""

    network: ipaddress.IPv4Network | ipaddress.IPv6Network
    country_code: str = ""
    asn: str = ""
    province: str = ""
    city: str = ""


class ProviderCapability(StrEnum):
    """Capabilities a provider must expose for downstream rules."""

    COUNTRY = "country"
    ASN = "asn"
    PROVINCE = "province"
    CITY = "city"


class RecordRule(Protocol):
    """Protocol implemented by record matching rules."""

    required_capabilities: frozenset[ProviderCapability]

    def match(self, record: GeoRecord) -> bool:
        """Return whether a record matches the rule."""
        ...
