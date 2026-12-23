import axios from 'axios';

export const API_BASE_URL =
  import.meta.env.VITE_API_URL ?? 'http://localhost:5062/api/v1';

export function createApiClient() {
  return axios.create({
    baseURL: API_BASE_URL,
  });
}
