import type { ItemType } from '../../../types/enums';

export interface PublicPackageSummary {
  id: string;
  title: string;
  slug: string;
  destination: string;
  country: string;
  startDate: string;
  endDate: string;
  basePrice: number;
  currency: string;
  capacity: number;
  coverImageUrl: string | null;
  itemsCount: number;
}

export interface PublicPackageItem {
  id: string;
  type: ItemType;
  title: string;
  description: string | null;
  startAt: string | null;
  endAt: string | null;
  location: string | null;
  sortOrder: number;
  price: number | null;
  currency: string | null;
  isIncluded: boolean;
}

export interface PublicPackageDetails {
  id: string;
  title: string;
  slug: string;
  description: string | null;
  destination: string;
  country: string;
  startDate: string;
  endDate: string;
  basePrice: number;
  currency: string;
  capacity: number;
  coverImageUrl: string | null;
  items: PublicPackageItem[];
}

export interface PublicPackageFilters {
  search?: string;
  destination?: string;
  minPrice?: number;
  maxPrice?: number;
  sort?: 'date_asc' | 'date_desc' | 'price_asc' | 'price_desc';
  page: number;
  pageSize: number;
}

export interface PublicPagedResult<T> {
  items: T[];
  page: number;
  pageSize: number;
  totalItems: number;
  totalPages: number;
}
