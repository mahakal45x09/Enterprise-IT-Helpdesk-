import { render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import App from "./App";
import * as apiClient from "./api/client";

describe("App Phase 1 Shell", () => {
  it("renders title and healthy backend status when API responds", async () => {
    vi.spyOn(apiClient, "fetchHealthStatus").mockResolvedValue({
      status: "healthy",
      service: "Enterprise IT Helpdesk & SAP Support System",
      environment: "development",
      version: "0.1.0",
      phase: "Phase 1 - Setup",
    });

    render(<App />);

    expect(
      screen.getByText(/Enterprise IT Helpdesk & SAP Support System/i)
    ).toBeInTheDocument();

    await waitFor(() => {
      expect(screen.getByText("healthy")).toBeInTheDocument();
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
