import { api } from './client';
import type { ClientTravelAccessDto, GrantClientAccessRequest } from './types';

export async function getAccessByPackage(
  packageId: string,
  signal?: AbortSignal,
): Promise<ClientTravelAccessDto[]> {
  const { data } = await api.get<ClientTravelAccessDto[]>(
    `/travel-packages/admin/${packageId}/access`,
    { signal },
  );

  return data;
}

export async function grantAccess(
  packageId: string,
  request: GrantClientAccessRequest,
): Promise<string> {
  const { data } = await api.post<string>(
    `/travel-packages/admin/${packageId}/access`,
    request,
  );

  return data;
}

export async function revokeAccess(packageId: string, accessId: string): Promise<void> {
  await api.delete(`/travel-packages/admin/${packageId}/access/${accessId}`);
}
