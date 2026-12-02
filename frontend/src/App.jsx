import { useEffect, useState } from "react";
import {
  fetchCategories,
  fetchHealthStatus,
  fetchPlants,
  fetchRoles,
  fetchSlaPolicies,
} from "./api/client";

export default function App() {
  const [health, setHealth] = useState(null);
  const [roles, setRoles] = useState([]);
  const [plants, setPlants] = useState([]);
  const [categories, setCategories] = useState([]);
  const [slaPolicies, setSlaPolicies] = useState([]);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;

    async function loadSystemSnapshot() {
      try {
        const healthData = await fetchHealthStatus();
        if (!active) return;
        setHealth(healthData);
        setError("");

        if (healthData.database === "connected") {
          const [rolesData, plantsData, categoriesData, slaData] =
            await Promise.all([
              fetchRoles(),
              fetchPlants(),
              fetchCategories(),
              fetchSlaPolicies(),
            ]);
          if (!active) return;
          setRoles(rolesData);
          setPlants(plantsData);
          setCategories(categoriesData);
          setSlaPolicies(slaData);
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

    loadSystemSnapshot();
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
              Educational Manufacturing IT Operations Simulation — Phase 3 DB Integration
            </p>
          </div>
          <span className="rounded-full bg-indigo-50 px-3 py-1 text-xs font-semibold text-indigo-700">
            Phase 3 Ready
          </span>
        </div>
      </header>

      <main className="mx-auto max-w-6xl space-y-6 px-6 py-8">
        <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
          <h2 className="text-base font-semibold text-slate-800">
            Backend &amp; PostgreSQL Connectivity
          </h2>
          {loading && (
            <p className="mt-2 text-sm text-slate-500">
              Checking FastAPI and PostgreSQL health...
            </p>
          )}
          {!loading && health && (
            <div className="mt-3 grid gap-4 sm:grid-cols-4">
              <div
                className={`rounded-lg p-3 ${
                  health.status === "healthy" ? "bg-emerald-50" : "bg-amber-50"
                }`}
              >
                <p className="text-xs font-medium text-slate-600">API Status</p>
                <p className="mt-1 text-sm font-semibold text-slate-900">
                  {health.status}
                </p>
              </div>
              <div
                className={`rounded-lg p-3 ${
                  health.database === "connected"
                    ? "bg-emerald-50"
                    : "bg-rose-50"
                }`}
              >
                <p className="text-xs font-medium text-slate-600">PostgreSQL</p>
                <p className="mt-1 text-sm font-semibold text-slate-900">
                  {health.database}
                </p>
              </div>
              <div className="rounded-lg bg-slate-100 p-3">
                <p className="text-xs font-medium text-slate-600">Environment</p>
                <p className="mt-1 text-sm font-semibold text-slate-900">
                  {health.environment}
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
              {error}
            </p>
          )}
        </section>

        <div className="grid gap-6 md:grid-cols-2">
          <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
            <h2 className="text-base font-semibold text-slate-800">
              RBAC Roles ({roles.length})
            </h2>
            <ul className="mt-3 space-y-2 text-sm text-slate-600">
              {roles.map((role) => (
                <li
                  key={role.id}
                  className="flex items-center justify-between rounded-md border border-slate-100 bg-slate-50 px-3 py-2"
                >
                  <span className="font-medium text-slate-800">
                    {role.display_name}
                  </span>
                  <span className="font-mono text-xs text-slate-500">
                    {role.name}
                  </span>
                </li>
              ))}
            </ul>
          </section>

          <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
            <h2 className="text-base font-semibold text-slate-800">
              Demo SLA Policies ({slaPolicies.length})
            </h2>
            <ul className="mt-3 space-y-2 text-sm text-slate-600">
              {slaPolicies.map((sla) => (
                <li
                  key={sla.id}
                  className="flex items-center justify-between rounded-md border border-slate-100 bg-slate-50 px-3 py-2"
                >
                  <span className="font-medium text-slate-800">
                    {sla.priority}
                  </span>
                  <span className="text-xs text-slate-500">
                    Resp {sla.response_time_minutes}m / Res{" "}
                    {Math.round(sla.resolution_time_minutes / 60)}h
                  </span>
                </li>
              ))}
            </ul>
          </section>

          <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
            <h2 className="text-base font-semibold text-slate-800">
              Simulated Manufacturing Plants ({plants.length})
            </h2>
            <ul className="mt-3 space-y-2 text-sm text-slate-600">
              {plants.map((plant) => (
                <li
                  key={plant.id}
                  className="flex items-center justify-between rounded-md border border-slate-100 bg-slate-50 px-3 py-2"
                >
                  <span className="font-medium text-slate-800">
                    {plant.name}
                  </span>
                  <span className="text-xs text-slate-500">
                    {plant.city}, {plant.state}
                  </span>
                </li>
              ))}
            </ul>
          </section>

          <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
            <h2 className="text-base font-semibold text-slate-800">
              Incident Categories ({categories.length})
            </h2>
            <ul className="mt-3 grid grid-cols-1 gap-2 text-sm text-slate-600 sm:grid-cols-2">
              {categories.map((category) => (
                <li
                  key={category.id}
                  className="rounded-md border border-slate-100 bg-slate-50 px-3 py-2"
                >
                  <p className="font-medium text-slate-800">{category.name}</p>
                  <p className="text-xs text-slate-500">
                    Default: {category.default_support_tier}
                    {category.is_sap_related ? " · Simulated SAP" : ""}
                  </p>
                </li>
              ))}
            </ul>
          </section>
        </div>
      </main>
    </div>
  );
}
