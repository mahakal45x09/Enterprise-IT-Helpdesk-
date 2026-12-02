import axios from "axios";

const apiBaseUrl =
  import.meta.env.VITE_API_BASE_URL || "http://localhost:8000/api/v1";

export const apiClient = axios.create({
  baseURL: apiBaseUrl,
  timeout: 10000,
  headers: {
    "Content-Type": "application/json",
  },
});

export async function fetchHealthStatus() {
  const response = await apiClient.get("/health");
  return response.data;
}

export async function fetchRoles() {
  const response = await apiClient.get("/metadata/roles");
  return response.data;
}

export async function fetchPlants() {
  const response = await apiClient.get("/metadata/plants");
  return response.data;
}

export async function fetchCategories() {
  const response = await apiClient.get("/metadata/categories");
  return response.data;
}

export async function fetchSlaPolicies() {
  const response = await apiClient.get("/metadata/sla-policies");
  return response.data;
}
