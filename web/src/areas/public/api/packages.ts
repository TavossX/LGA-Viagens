import { publicApi } from '../../../api/publicClient';
import type {
  PublicPackageDetails,
  PublicPackageFilters,
  PublicPackageSummary,
  PublicPagedResult,
} from './types';

export async function getPublicPackages(
  filters: PublicPackageFilters,
  signal?: AbortSignal,
): Promise<PublicPagedResult<PublicPackageSummary>> {
  const { data } = await publicApi.get<PublicPagedResult<PublicPackageSummary>>(
    '/travel-packages',
    {
      params: {
        search: filters.search?.trim() || undefined,
        destination: filters.destination?.trim() || undefined,
        minPrice: filters.minPrice,
        maxPrice: filters.maxPrice,
        sort: filters.sort,
        page: filters.page,
        pageSize: filters.pageSize,
      },
      signal,
    },
  );

  return data;
}

export async function getPublicPackageBySlug(
  slug: string,
  signal?: AbortSignal,
): Promise<PublicPackageDetails> {
  const { data } = await publicApi.get<PublicPackageDetails>(
    `/travel-packages/slug/${encodeURIComponent(slug)}`,
    { signal },
  );

  return data;
}
