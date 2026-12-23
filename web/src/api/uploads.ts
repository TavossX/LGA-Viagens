import { api } from './client';

export interface UploadImageResponse {
  url: string;
}

export interface UploadVoucherResponse {
  storageKey: string;
  fileName: string;
  url: string;
}

export async function uploadImage(file: File): Promise<string> {
  const formData = new FormData();
  formData.append('file', file);

  const { data } = await api.post<UploadImageResponse>('/uploads/images', formData);

  return data.url;
}

export async function uploadVoucher(file: File): Promise<UploadVoucherResponse> {
  const formData = new FormData();
  formData.append('file', file);

  const { data } = await api.post<UploadVoucherResponse>('/uploads/vouchers', formData);

  return data;
}
