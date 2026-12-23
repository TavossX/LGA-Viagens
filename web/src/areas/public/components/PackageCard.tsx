import { Badge, Box, Flex, HStack, Icon, Text } from '@chakra-ui/react';
import { ArrowUpRight, CalendarDays, MapPin, Users } from 'lucide-react';
import { Link as RouterLink } from 'react-router-dom';
import { formatCurrency, formatPeriod } from '../../../utils/format';
import type { PublicPackageSummary } from '../api/types';
import DestinationImage from './DestinationImage';
import { getPackageImage } from '../utils/media';
import { getDurationInDays } from '../utils/package';

export default function PackageCard({ travelPackage }: { travelPackage: PublicPackageSummary }) {
  const duration = getDurationInDays(travelPackage.startDate, travelPackage.endDate);

  return (
    <Box
      as={RouterLink}
      to={`/pacotes/${travelPackage.slug}`}
      display="flex"
      flexDirection="column"
      bg="white"
      borderWidth="1px"
      borderColor="blackAlpha.100"
      borderRadius="2xl"
      overflow="hidden"
      transition="transform 0.3s ease, box-shadow 0.3s ease"
      _hover={{ transform: 'translateY(-4px)', boxShadow: '0 24px 60px rgba(0, 27, 61, 0.12)' }}
      _focusVisible={{ boxShadow: 'outline' }}
    >
      <Box className="public-image-frame" position="relative" aspectRatio="4 / 3" bg="brand.900">
        <DestinationImage
          src={getPackageImage(travelPackage, 'card')}
          alt={`Destino ${travelPackage.destination}`}
          fallbackLabel={travelPackage.destination}
        />
        <Box
          position="absolute"
          inset={0}
          bgGradient="linear(to-t, rgba(0, 27, 61, 0.38), transparent 48%)"
          pointerEvents="none"
        />
        <Badge
          position="absolute"
          top={4}
          left={4}
          bg="rgba(255, 255, 255, 0.92)"
          color="brand.900"
          px={3}
          py={1}
          backdropFilter="blur(8px)"
        >
          {travelPackage.country}
        </Badge>
      </Box>

      <Flex direction="column" flex="1" p={{ base: 5, md: 6 }}>
        <HStack justify="space-between" align="center" spacing={3}>
          <HStack spacing={1.5} color="brand.700" fontSize="sm" fontWeight="600">
            <Icon as={MapPin} boxSize={4} />
            <Text>{travelPackage.destination}</Text>
          </HStack>
          <Text fontSize="xs" color="neutral.500">
            {duration} dias
          </Text>
        </HStack>

        <Text mt={3} fontSize={{ base: 'xl', md: '2xl' }} fontWeight="700" color="neutral.900" lineHeight="1.15">
          {travelPackage.title}
        </Text>

        <HStack mt={4} spacing={1.5} color="neutral.600" fontSize="sm">
          <Icon as={CalendarDays} boxSize={4} />
          <Text>{formatPeriod(travelPackage.startDate, travelPackage.endDate)}</Text>
        </HStack>

        <HStack mt={2} spacing={1.5} color="neutral.600" fontSize="sm">
          <Icon as={Users} boxSize={4} />
          <Text>Até {travelPackage.capacity} viajantes</Text>
          <Text color="neutral.300">·</Text>
          <Text>{travelPackage.itemsCount > 0 ? `${travelPackage.itemsCount} experiências` : 'Roteiro sob consulta'}</Text>
        </HStack>

        <Flex mt="auto" pt={6} align="flex-end" justify="space-between" gap={4}>
          <Box>
            <Text fontSize="xs" color="neutral.500">
              A partir de
            </Text>
            <Text fontSize={{ base: '2xl', md: '3xl' }} fontWeight="700" color="brand.800" lineHeight="1.1">
              {formatCurrency(travelPackage.basePrice, travelPackage.currency)}
            </Text>
            <Text fontSize="xs" color="neutral.500">
              por pessoa
            </Text>
          </Box>
          <Flex
            align="center"
            justify="center"
            boxSize={11}
            borderRadius="full"
            bg="brand.50"
            color="brand.800"
            flexShrink={0}
          >
            <Icon as={ArrowUpRight} boxSize={5} />
          </Flex>
        </Flex>
      </Flex>
    </Box>
  );
}
