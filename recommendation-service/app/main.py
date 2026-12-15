from app.api.routes import router as api_router
from app.views.web import router as web_router
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="ScentCraft - Recommendation Service",
    description="Motor de cálculo de similitud olfativa desacoplado",
    version="1.2.0"
)

# --- PERMITIR PETICIONES CROSS-ORIGIN (CORS) ---
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(api_router)
app.include_router(web_router)