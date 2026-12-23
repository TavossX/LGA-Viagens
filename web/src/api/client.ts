import axios from 'axios';
import { createApiClient } from './http';

export const STAFF_TOKEN_KEY = 'lga.staff.token';
export const STAFF_LOGIN_PATH = '/admin/login';

export const api = createApiClient();

api.interceptors.request.use((config) => {
  const token = localStorage.getItem(STAFF_TOKEN_KEY);

  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }

  return config;
});

api.interceptors.response.use(
  (response) => response,
  (error: unknown) => {
    if (axios.isAxiosError(error) && error.response?.status === 401) {
      localStorage.removeItem(STAFF_TOKEN_KEY);

      if (window.location.pathname !== STAFF_LOGIN_PATH) {
        const redirect = `${window.location.pathname}${window.location.search}`;
        window.location.assign(
          `${STAFF_LOGIN_PATH}?redirect=${encodeURIComponent(redirect)}`,
        );
      }
    }

    return Promise.reject(error);
  },
);
