import type { PublicPackageDetails, PublicPackageSummary } from '../api/types';

type MediaVariant = 'hero' | 'card' | 'detail';

interface DestinationMedia {
  hero: string;
  card: string;
  detail: string;
}

const unsplash = (id: string, width = 1600) =>
  `https://images.unsplash.com/${id}?auto=format&fit=crop&w=${width}&q=82`;

const destinationMedia: Record<string, DestinationMedia> = {
  lisboa: {
    hero: unsplash('photo-1555881400-74d7acaacd8b', 2000),
    card: unsplash('photo-1585208798174-6cedd86e019a', 1200),
    detail: unsplash('photo-1539037116277-4db20889f2d4', 1800),
  },
  portugal: {
    hero: unsplash('photo-1555881400-74d7acaacd8b', 2000),
    card: unsplash('photo-1585208798174-6cedd86e019a', 1200),
    detail: unsplash('photo-1539037116277-4db20889f2d4', 1800),
  },
};

const fallbackMedia: DestinationMedia = {
  hero: unsplash('photo-1436491865332-7a61a109cc05', 2000),
  card: unsplash('photo-1464822759023-fed622ff2c3b', 1200),
  detail: unsplash('photo-1516483638261-f4dbaf036963', 1800),
};

function normalize(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}

function mediaFor(destination: string, country: string): DestinationMedia {
  const byDestination = destinationMedia[normalize(destination)];
  if (byDestination) return byDestination;

  return destinationMedia[normalize(country)] ?? fallbackMedia;
}

export function getPackageImage(
  travelPackage: PublicPackageSummary | PublicPackageDetails,
  variant: MediaVariant,
): string {
  if (travelPackage.coverImageUrl) return travelPackage.coverImageUrl;
  return mediaFor(travelPackage.destination, travelPackage.country)[variant];
}

export const publicMedia = {
  travelDesign: unsplash('photo-1488646953014-85cb44e25828', 1200),
  accompaniment: unsplash('photo-1464822759023-fed622ff2c3b', 1200),
  customTrip: unsplash('photo-1570077188670-e3a8d69ac5ff', 1600),
  closing: unsplash('photo-1507525428034-b723cf961d3e', 2000),
  catalog: unsplash('photo-1513735492246-483525079686', 1800),
  contact: unsplash('photo-1503220317375-aaad61436b1b', 1600),
};
