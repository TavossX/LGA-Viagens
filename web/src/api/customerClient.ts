import { createApiClient } from './http';

export const CUSTOMER_TOKEN_KEY = 'lga.customer.token';
export const CUSTOMER_LOGIN_PATH = '/conta/entrar';

export const customerApi = createApiClient();

customerApi.interceptors.request.use((config) => {
  const token = localStorage.getItem(CUSTOMER_TOKEN_KEY);

  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }

  return config;
});

customerApi.interceptors.response.use(
  (response) => response,
  (error: unknown) => {
    if (
      error &&
      typeof error === 'object' &&
      'response' in error &&
      (error as { response?: { status?: number } }).response?.status === 401
    ) {
      localStorage.removeItem(CUSTOMER_TOKEN_KEY);

      if (window.location.pathname !== CUSTOMER_LOGIN_PATH) {
        const redirect = `${window.location.pathname}${window.location.search}`;
        window.location.assign(
          `${CUSTOMER_LOGIN_PATH}?redirect=${encodeURIComponent(redirect)}`,
        );
      }
    }

    return Promise.reject(error);
  },
);
