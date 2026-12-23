import { Flex, Image, Text } from '@chakra-ui/react';
import { useState } from 'react';

interface DestinationImageProps {
  src: string;
  alt: string;
  fallbackLabel?: string;
  objectPosition?: string;
  loading?: 'eager' | 'lazy';
}

export default function DestinationImage({
  src,
  alt,
  fallbackLabel,
  objectPosition,
  loading = 'lazy',
  crossOrigin = 'anonymous',
}: DestinationImageProps & { crossOrigin?: 'anonymous' | 'use-credentials' }) {
  const [failedSrc, setFailedSrc] = useState<string | null>(null);

  if (!src || failedSrc === src) {
    return (
      <Flex
        align="center"
        justify="center"
        w="full"
        h="full"
        minH="160px"
        bgGradient="linear(135deg, brand.950, brand.600)"
        color="white"
      >
        <Text fontSize="sm" fontWeight="700" letterSpacing="0.18em" textTransform="uppercase">
          {fallbackLabel ?? 'LGA Viagens'}
        </Text>
      </Flex>
    );
  }

  return (
    <Image
      src={src}
      alt={alt}
      w="full"
      h="full"
      objectFit="cover"
      objectPosition={objectPosition}
      loading={loading}
      decoding="async"
      crossOrigin={crossOrigin}
      onError={() => setFailedSrc(src)}
    />
  );
}
