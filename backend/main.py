from fastapi import FastAPI, HTTPException, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime, timedelta
from jose import jwt
import bcrypt
import os

from database import get_db_connection

SECRET_KEY = "super_secret_key_change_me"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 8

app = FastAPI(title="Paquexpress API - MySQL + OSM")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class LoginRequest(BaseModel):
    username: str
    password: str

class LoginResponse(BaseModel):
    success: bool
    access_token: Optional[str] = None
    user_id: Optional[int] = None
    user_name: Optional[str] = None
    message: str

class PackageOut(BaseModel):
    id: int
    code: str
    address: str
    recipient: str
    lat: float
    lng: float

class DeliveryResponse(BaseModel):
    success: bool
    message: str

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None):
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

@app.get("/")
def root():
    return {"message": "API Paquexpress MySQL funcionando"}

@app.post("/login", response_model=LoginResponse)
def login(data: LoginRequest):
    conn = get_db_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT id, full_name, password_hash FROM users WHERE username = %s",
        (data.username,),
    )
    row = cursor.fetchone()

    if not row:
        conn.close()
        return LoginResponse(success=False, message="Usuario no encontrado")

    user_id, full_name, password_hash = row

    if not bcrypt.checkpw(data.password.encode("utf-8"), password_hash.encode("utf-8")):
        conn.close()
        return LoginResponse(success=False, message="Contraseña incorrecta")

    access_token = create_access_token({"sub": str(user_id)})

    conn.close()
    return LoginResponse(
        success=True,
        access_token=access_token,
        user_id=user_id,
        user_name=full_name or data.username,
        message="Login correcto",
    )

@app.get("/packages/assigned", response_model=List[PackageOut])
def get_assigned_packages(agent_id: int):
    conn = get_db_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        SELECT p.id, p.code, p.address, p.recipient, p.lat, p.lng
        FROM packages p
        LEFT JOIN deliveries d ON d.package_id = p.id
        WHERE p.agent_id = %s AND d.id IS NULL        """,
        (agent_id,),
    )
    rows = cursor.fetchall()
    conn.close()

    packages = [
        PackageOut(
            id=row[0],
            code=row[1],
            address=row[2],
            recipient=row[3],
            lat=float(row[4]),
            lng=float(row[5]),
        )
        for row in rows
    ]
    return packages

EVIDENCES_DIR = "evidences"
os.makedirs(EVIDENCES_DIR, exist_ok=True)

@app.post("/deliveries", response_model=DeliveryResponse)
async def register_delivery(
    package_id: int = Form(...),
    agent_id: int = Form(...),
    latitude: float = Form(...),
    longitude: float = Form(...),
    photo: UploadFile = File(...),
):
    file_ext = os.path.splitext(photo.filename)[1]
    file_name = f"pkg_{package_id}_{int(datetime.utcnow().timestamp())}{file_ext}"
    save_path = os.path.join(EVIDENCES_DIR, file_name)

    with open(save_path, "wb") as f:
        content = await photo.read()
        f.write(content)

    conn = get_db_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        INSERT INTO deliveries (package_id, agent_id, photo_path, latitude, longitude)
        VALUES (%s, %s, %s, %s, %s)
        """,
        (package_id, agent_id, save_path, latitude, longitude),
    )

    conn.commit()
    conn.close()

    return DeliveryResponse(success=True, message="Entrega registrada correctamente")
