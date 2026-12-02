# Enterprise IT Helpdesk & SAP Support Management System

> **Educational Simulation Notice:** This project is an independent, educational enterprise IT & SAP-support simulation designed around multi-plant manufacturing support operations. It is **not** affiliated with Aarti Industries or SAP SE, and uses demonstration SLA targets and simulated support categories.

## Current Status: Phase 1 — Requirements Analysis & Project Setup

- **Documentation:** See [docs/01-requirements-and-architecture.md](docs/01-requirements-and-architecture.md) for the business problem statement, functional/non-functional requirements, RBAC workflows, system architecture, and 11-phase roadmap.
- **Backend:** FastAPI application skeleton with `/api/v1/health` and configuration management.
- **Frontend:** React + Vite + Tailwind CSS starter portal connected to the backend health endpoint.

## Quick Start (Windows PowerShell)

### 1. Environment Setup
```powershell
Copy-Item .env.example .env
```

### 2. Run Backend (FastAPI)
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```
- Swagger UI: `http://localhost:8000/docs`
- Health Check: `http://localhost:8000/api/v1/health`

### 3. Run Frontend (React + Vite)
```powershell
cd frontend
npm install
npm run dev
```
- Frontend URL: `http://localhost:5173`
