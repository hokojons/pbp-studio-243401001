from enum import Enum

from pydantic import BaseModel, Field


class Olahraga(str, Enum):
    voli = "voli"
    basket = "basket"


class Status(str, Enum):
    terbuka = "terbuka"
    penuh = "penuh"
    selesai = "selesai"


class Urut(str, Enum):
    terbaru = "terbaru"
    terlama = "terlama"


class SparingIn(BaseModel):
    olahraga: Olahraga
    judul: str = Field(min_length=1)
    lokasi: str = Field(min_length=1)
    jadwal: str = Field(min_length=1, description="contoh: 2026-11-22 16:00")
    level: str = Field(min_length=1, description="contoh: pemula / menengah / mahir")
    status: Status = Status.terbuka


class PermintaanIn(BaseModel):
    nama_tim: str = Field(min_length=1)
    kontak: str = Field(min_length=1)
    pesan: str = ""
