import { useEffect, useState } from "react";
import { fetchHealthStatus } from "./api/client";

const ROLES = [
  "Employee",
  "L1 Support Engineer",
  "L2 Support Engineer",
  "L3 Support Engineer",
  "Admin",
];

const SIMULATED_CATEGORIES = [
  "SAP Login & Authorization",
  "SAP MM (Materials Management)",
  "SAP PP (Production Planning)",
  "SAP SD (Sales & Distribution)",
  "SAP FI/CO (Finance & Controlling)",
  "Printers & Barcode Scanners",
  "Plant Network & VPN",
  "Warehouse & Dispatch Apps",
];

export default function App() {
  const [health, setHealth] = useState(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;

    async function loadHealth() {
      try {
        const data = await fetchHealthStatus();
        if (active) {
          setHealth(data);
          setError("");
        }
      } catch {
        if (active) {
          setError("Backend API is currently unreachable at /api/v1/health.");
        }
      } finally {
        if (active) {
          setLoading(false);
        }
      }
    }

    loadHealth();
    return () => {
      active = false;
    };
  }, []);

  return (
    <div className="min-h-screen bg-slate-50">
      <header className="border-b border-slate-200 bg-white">
        <div className="mx-auto flex max-w-6xl items-center justify-between px-6 py-4">
          <div>
            <h1 className="text-xl font-bold text-slate-900">
              Enterprise IT Helpdesk &amp; SAP Support System
            </h1>
            <p className="text-sm text-slate-500">
              Educational Manufacturing IT Operations Simulation — Phase 1 Setup
            </p>
          </div>
          <span className="rounded-full bg-indigo-50 px-3 py-1 text-xs font-semibold text-indigo-700">
            Phase 1 Ready
          </span>
        </div>
      </header>

      <main className="mx-auto max-w-6xl space-y-6 px-6 py-8">
        <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
          <h2 className="text-base font-semibold text-slate-800">
            Backend API Connectivity
          </h2>
          {loading && (
            <p className="mt-2 text-sm text-slate-500">
              Checking FastAPI service health...
            </p>
          )}
          {!loading && health && (
            <div className="mt-3 grid gap-4 sm:grid-cols-4">
              <div className="rounded-lg bg-emerald-50 p-3">
                <p className="text-xs font-medium text-emerald-700">Status</p>
                <p className="mt-1 text-sm font-semibold text-emerald-900">
                  {health.status}
                </p>
              </div>
              <div className="rounded-lg bg-slate-100 p-3">
                <p className="text-xs font-medium text-slate-600">Environment</p>
                <p className="mt-1 text-sm font-semibold text-slate-900">
                  {health.environment}
                </p>
              </div>
              <div className="rounded-lg bg-slate-100 p-3">
                <p className="text-xs font-medium text-slate-600">Version</p>
                <p className="mt-1 text-sm font-semibold text-slate-900">
                  {health.version}
                </p>
              </div>
              <div className="rounded-lg bg-slate-100 p-3">
                <p className="text-xs font-medium text-slate-600">Milestone</p>
                <p className="mt-1 text-sm font-semibold text-slate-900">
                  {health.phase}
                </p>
              </div>
            </div>
          )}
          {!loading && error && (
            <p className="mt-3 rounded-lg bg-amber-50 p-3 text-sm text-amber-800">
              {error} Start FastAPI with{" "}
              <code className="font-mono">uvicorn app.main:app --reload</code>.
            </p>
          )}
        </section>

        <div className="grid gap-6 md:grid-cols-2">
          <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
            <h2 className="text-base font-semibold text-slate-800">
              Planned Support Roles (RBAC)
            </h2>
            <ul className="mt-3 space-y-2 text-sm text-slate-600">
              {ROLES.map((role) => (
                <li
                  key={role}
                  className="rounded-md border border-slate-100 bg-slate-50 px-3 py-2"
                >
                  {role}
                </li>
              ))}
            </ul>
          </section>

          <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
            <h2 className="text-base font-semibold text-slate-800">
              Simulated Manufacturing &amp; SAP Categories
            </h2>
            <ul className="mt-3 grid grid-cols-1 gap-2 text-sm text-slate-600 sm:grid-cols-2">
              {SIMULATED_CATEGORIES.map((category) => (
                <li
                  key={category}
                  className="rounded-md border border-slate-100 bg-slate-50 px-3 py-2"
                >
                  {category}
                </li>
              ))}
            </ul>
          </section>
        </div>
      </main>
    </div>
  );
}
