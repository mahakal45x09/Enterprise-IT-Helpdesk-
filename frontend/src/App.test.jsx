import { render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi, beforeEach } from "vitest";
import App from "./App";
import * as apiClient from "./api/client";

describe("App Phase 3 Shell", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it("renders database connected status and live metadata lists", async () => {
    vi.spyOn(apiClient, "fetchHealthStatus").mockResolvedValue({
      status: "healthy",
      database: "connected",
      service: "Enterprise IT Helpdesk & SAP Support System",
      environment: "development",
      version: "0.3.0",
      phase: "Phase 3 - Database Integration",
    });
    vi.spyOn(apiClient, "fetchRoles").mockResolvedValue([
      { id: 1, name: "Employee", display_name: "Employee" },
    ]);
    vi.spyOn(apiClient, "fetchPlants").mockResolvedValue([
      {
        id: 1,
        code: "PLT-VAPI-01",
        name: "Vapi Manufacturing Unit 1",
        location_type: "Manufacturing Plant",
        city: "Vapi",
        state: "Gujarat",
        is_active: true,
      },
    ]);
    vi.spyOn(apiClient, "fetchCategories").mockResolvedValue([
      {
        id: 1,
        code: "SAP-MM",
        name: "SAP MM (Materials Management)",
        default_support_tier: "L2",
        is_sap_related: true,
        is_active: true,
      },
    ]);
    vi.spyOn(apiClient, "fetchSlaPolicies").mockResolvedValue([
      {
        id: 1,
        priority: "Critical",
        response_time_minutes: 15,
        resolution_time_minutes: 240,
        is_active: true,
      },
    ]);

    render(<App />);

    await waitFor(() => {
      expect(screen.getByText("connected")).toBeInTheDocument();
      expect(
        screen.getByText("Vapi Manufacturing Unit 1")
      ).toBeInTheDocument();
      expect(
        screen.getByText("SAP MM (Materials Management)")
      ).toBeInTheDocument();
    });
  });

  it("shows fallback alert when backend health check fails", async () => {
    vi.spyOn(apiClient, "fetchHealthStatus").mockRejectedValue(
      new Error("Network error")
    );

    render(<App />);

    await waitFor(() => {
      expect(
        screen.getByText(/Backend API is currently unreachable/i)
      ).toBeInTheDocument();
    });
  });
});
