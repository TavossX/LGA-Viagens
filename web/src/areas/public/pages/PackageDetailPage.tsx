import {
  Badge,
  Box,
  Button,
  Container,
  Divider,
  Flex,
  Grid,
  Heading,
  HStack,
  Icon,
  SimpleGrid,
  Skeleton,
  Text,
  VStack,
} from '@chakra-ui/react';
import {
  ArrowLeft,
  CalendarDays,
  CheckCircle2,
  Compass,
  MapPin,
  MessageCircle,
  Users,
} from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link as RouterLink, useParams } from 'react-router-dom';
import { getApiErrorMessage } from '../../../utils/apiError';
import { formatCurrency, formatDate, formatPeriod } from '../../../utils/format';
import { useDocumentMeta } from '../../../shared/hooks/useDocumentMeta';
import { getWhatsAppUrl } from '../../../shared/utils/whatsapp';
import { getPublicPackageBySlug } from '../api/packages';
import type { PublicPackageDetails, PublicPackageItem } from '../api/types';
import DestinationImage from '../components/DestinationImage';
import { getPackageImage } from '../utils/media';

const itemTypeLabels: Record<PublicPackageItem['type'], string> = {
  Flight: 'Voo',
  Hotel: 'Hospedagem',
  Transfer: 'Transfer',
  Tour: 'Passeio',
  Insurance: 'Seguro',
  Cruise: 'Cruzeiro',
  CarRental: 'Aluguel de carro',
  Other: 'Outro',
};

function ItineraryItem({ item, isLast }: { item: PublicPackageItem; isLast: boolean }) {
  return (
    <Flex gap={4} align="flex-start">
      <VStack spacing={0} align="center" alignSelf="stretch">
        <Flex
          align="center"
          justify="center"
          boxSize={10}
          borderRadius="full"
          bg="brand.50"
          color="brand.800"
          flexShrink={0}
        >
          <Icon as={CheckCircle2} boxSize={5} />
        </Flex>
        {!isLast && <Box w="1px" flex="1" bg="neutral.200" mt={2} />}
      </VStack>

      <Box flex="1" pb={8}>
        <HStack spacing={2} flexWrap="wrap" rowGap={2}>
          <Badge bg="brand.50" color="brand.800">
            {itemTypeLabels[item.type] ?? item.type}
          </Badge>
          {item.isIncluded ? (
            <Badge bg="green.50" color="green.700">
              Incluído
            </Badge>
          ) : item.price !== null ? (
            <Badge bg="sand.100" color="sand.800">
              {formatCurrency(item.price, item.currency ?? undefined)}
            </Badge>
          ) : null}
        </HStack>

        <Text mt={2} fontWeight="600" color="neutral.900" fontSize="lg">
          {item.title}
        </Text>

        {item.description && (
          <Text mt={1} fontSize="sm" color="neutral.600" whiteSpace="pre-wrap" lineHeight="tall">
            {item.description}
          </Text>
        )}

        <HStack spacing={4} mt={3} color="neutral.500" fontSize="sm" flexWrap="wrap" rowGap={1}>
          {item.startAt && (
            <HStack spacing={1.5}>
              <Icon as={CalendarDays} boxSize={4} />
              <Text>{formatDate(item.startAt)}</Text>
            </HStack>
          )}
          {item.location && (
            <HStack spacing={1.5}>
              <Icon as={MapPin} boxSize={4} />
              <Text>{item.location}</Text>
            </HStack>
          )}
        </HStack>
      </Box>
    </Flex>
  );
}

function InfoCard({
  icon,
  label,
  value,
}: {
  icon: typeof CalendarDays;
  label: string;
  value: string;
}) {
  return (
    <Flex
      gap={3}
      align="flex-start"
      borderWidth="1px"
      borderColor="blackAlpha.100"
      borderRadius="xl"
      p={4}
      bg="white"
    >
      <Flex
        align="center"
        justify="center"
        boxSize={9}
        borderRadius="full"
        bg="brand.50"
        color="brand.800"
        flexShrink={0}
      >
        <Icon as={icon} boxSize={4} />
      </Flex>
      <Box>
        <Text fontSize="xs" color="neutral.500">
          {label}
        </Text>
        <Text fontSize="sm" fontWeight="600" color="neutral.800">
          {value}
        </Text>
      </Box>
    </Flex>
  );
}

export default function PackageDetailPage() {
  const { slug = '' } = useParams<{ slug: string }>();
  const [travelPackage, setTravelPackage] = useState<PublicPackageDetails | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useDocumentMeta(
    travelPackage ? `${travelPackage.title} | LGA Viagens` : 'Pacote de viagem | LGA Viagens',
    travelPackage?.description ??
      'Conheça os detalhes, o roteiro e os valores deste pacote da LGA Viagens.',
  );

  useEffect(() => {
    const controller = new AbortController();

    setIsLoading(true);
    setError(null);
    setTravelPackage(null);

    getPublicPackageBySlug(slug, controller.signal)
      .then(setTravelPackage)
      .catch((requestError: unknown) => {
        if (!controller.signal.aborted) {
          setError(getApiErrorMessage(requestError));
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) {
          setIsLoading(false);
        }
      });

    return () => controller.abort();
  }, [slug]);

  if (isLoading) {
    return (
      <Container maxW="1280px" px={{ base: 5, md: 8 }} py={{ base: 8, md: 12 }}>
        <Skeleton height={{ base: '320px', md: '420px' }} borderRadius="2xl" mb={8} />
        <Grid templateColumns={{ base: '1fr', lg: 'minmax(0, 1fr) 380px' }} gap={10}>
          <Skeleton height="420px" borderRadius="2xl" />
          <Skeleton height="280px" borderRadius="2xl" />
        </Grid>
      </Container>
    );
  }

  if (error || !travelPackage) {
    return (
      <Container maxW="3xl" px={{ base: 5, md: 8 }} py={{ base: 16, md: 24 }} textAlign="center">
        <Heading as="h1" size="lg">
          Pacote indisponível
        </Heading>
        <Text mt={3} color="neutral.600">
          {error ?? 'Este pacote não está mais disponível ou o endereço está incorreto.'}
        </Text>
        <HStack justify="center" mt={6} spacing={3} flexWrap="wrap">
          <Button
            as={RouterLink}
            to="/pacotes"
            borderRadius="full"
            leftIcon={<Icon as={ArrowLeft} boxSize={4} />}
          >
            Voltar para o catálogo
          </Button>
          <Button as={RouterLink} to="/contato" variant="outline" borderRadius="full">
            Falar com a equipe
          </Button>
        </HStack>
      </Container>
    );
  }

  const whatsappUrl = getWhatsAppUrl(
    `Olá! Tenho interesse no pacote "${travelPackage.title}" (${formatPeriod(
      travelPackage.startDate,
      travelPackage.endDate,
    )}). Podem me passar mais informações?`,
  );

  return (
    <Box>
      <Box
        position="relative"
        overflow="hidden"
        bg="brand.950"
        minH={{ base: '460px', md: '560px' }}
        display="flex"
        alignItems="flex-end"
      >
        <Box position="absolute" inset={0} className="public-image-frame">
          <DestinationImage
            src={getPackageImage(travelPackage, 'detail')}
            alt={`Destino ${travelPackage.destination}`}
            fallbackLabel={travelPackage.destination}
            loading="eager"
          />
        </Box>
        <Box
          position="absolute"
          inset={0}
          bgGradient="linear(to-t, rgba(0, 27, 61, 0.94) 0%, rgba(0, 27, 61, 0.5) 58%, rgba(0, 27, 61, 0.12) 100%)"
          pointerEvents="none"
        />

        <Container
          maxW="1280px"
          px={{ base: 5, md: 8 }}
          pt={{ base: 20, md: 24 }}
          pb={{ base: 10, md: 14 }}
          position="relative"
          zIndex={1}
        >
          <VStack align="flex-start" spacing={4} maxW="3xl">
            <Button
              as={RouterLink}
              to="/pacotes"
              variant="ghost"
              size="sm"
              color="whiteAlpha.800"
              _hover={{ bg: 'whiteAlpha.100', color: 'white' }}
              leftIcon={<Icon as={ArrowLeft} boxSize={4} />}
            >
              Voltar para o catálogo
            </Button>

            <HStack spacing={2} flexWrap="wrap" rowGap={2}>
              <Badge bg="whiteAlpha.200" color="white">
                {travelPackage.country}
              </Badge>
              <HStack spacing={1.5} color="whiteAlpha.800" fontSize="sm" fontWeight="600">
                <Icon as={MapPin} boxSize={4} />
                <Text>{travelPackage.destination}</Text>
              </HStack>
            </HStack>

            <Heading
              as="h1"
              fontSize={{ base: '4xl', md: '6xl' }}
              lineHeight="1.02"
              color="white"
            >
              {travelPackage.title}
            </Heading>

            <HStack spacing={6} color="whiteAlpha.800" fontSize="sm" flexWrap="wrap" rowGap={2}>
              <HStack spacing={1.5}>
                <Icon as={CalendarDays} boxSize={4} />
                <Text>{formatPeriod(travelPackage.startDate, travelPackage.endDate)}</Text>
              </HStack>
              <HStack spacing={1.5}>
                <Icon as={Users} boxSize={4} />
                <Text>Até {travelPackage.capacity} viajantes</Text>
              </HStack>
            </HStack>
          </VStack>
        </Container>
      </Box>

      <Container maxW="1280px" px={{ base: 5, md: 8 }} py={{ base: 10, md: 14 }}>
        <Grid
          templateColumns={{ base: '1fr', lg: 'minmax(0, 1fr) 380px' }}
          gap={{ base: 10, lg: 14 }}
          alignItems="start"
        >
          <Box>
            <Box>
              <Heading as="h2" fontSize={{ base: '2xl', md: '3xl' }}>
                Sobre a viagem
              </Heading>
              <Text mt={4} color="neutral.600" fontSize={{ base: 'md', md: 'lg' }} lineHeight="tall" whiteSpace="pre-wrap">
                {travelPackage.description ??
                  'Fale com a nossa equipe para conhecer todos os detalhes deste roteiro.'}
              </Text>
            </Box>

            <Divider my={10} borderColor="blackAlpha.100" />

            <Box>
              <Heading as="h2" fontSize={{ base: '2xl', md: '3xl' }}>
                O que está incluso
              </Heading>
              <Text mt={2} color="neutral.600">
                O roteiro é organizado pela nossa equipe e pode ser ajustado conforme a sua
                necessidade.
              </Text>

              {travelPackage.items.length === 0 ? (
                <Flex
                  direction={{ base: 'column', md: 'row' }}
                  align={{ base: 'flex-start', md: 'center' }}
                  justify="space-between"
                  gap={5}
                  bg="sand.50"
                  borderRadius="2xl"
                  p={{ base: 6, md: 8 }}
                  mt={6}
                >
                  <Box>
                    <Heading as="h3" size="md">
                      Roteiro sob consulta
                    </Heading>
                    <Text mt={2} color="neutral.600" maxW="xl">
                      Fale com a nossa equipe para conhecer o roteiro completo, os itens inclusos e
                      os valores deste pacote.
                    </Text>
                  </Box>
                  <Button
                    as="a"
                    href={whatsappUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    borderRadius="full"
                    flexShrink={0}
                    leftIcon={<Icon as={MessageCircle} boxSize={4} />}
                  >
                    Pedir roteiro
                  </Button>
                </Flex>
              ) : (
                <VStack align="stretch" spacing={0} mt={6}>
                  {travelPackage.items.map((item, index) => (
                    <ItineraryItem
                      key={item.id}
                      item={item}
                      isLast={index === travelPackage.items.length - 1}
                    />
                  ))}
                </VStack>
              )}
            </Box>

            <Divider my={10} borderColor="blackAlpha.100" />

            <Box>
              <Heading as="h2" fontSize={{ base: '2xl', md: '3xl' }}>
                Detalhes da saída
              </Heading>
              <SimpleGrid columns={{ base: 1, sm: 2 }} spacing={4} mt={5}>
                <InfoCard
                  icon={CalendarDays}
                  label="Período"
                  value={formatPeriod(travelPackage.startDate, travelPackage.endDate)}
                />
                <InfoCard
                  icon={Users}
                  label="Capacidade"
                  value={`Até ${travelPackage.capacity} viajantes`}
                />
                <InfoCard
                  icon={MapPin}
                  label="Destino"
                  value={`${travelPackage.destination}, ${travelPackage.country}`}
                />
                <InfoCard
                  icon={Compass}
                  label="Roteiro"
                  value={
                    travelPackage.items.length > 0
                      ? `${travelPackage.items.length} experiências`
                      : 'Sob medida'
                  }
                />
              </SimpleGrid>
            </Box>
          </Box>

          <Box position={{ lg: 'sticky' }} top={{ lg: '104px' }}>
            <Box
              bg="white"
              borderWidth="1px"
              borderColor="blackAlpha.100"
              borderRadius="2xl"
              p={{ base: 6, md: 7 }}
              boxShadow="0 20px 50px rgba(0, 27, 61, 0.08)"
            >
              <Text fontSize="sm" color="neutral.500">
                Valor base por pessoa
              </Text>
              <Text fontSize="3xl" fontWeight="700" color="brand.800" mt={1}>
                {formatCurrency(travelPackage.basePrice, travelPackage.currency)}
              </Text>
              <Text fontSize="sm" color="neutral.500" mt={2}>
                Saída em {formatDate(travelPackage.startDate)}
              </Text>

              <Button
                as="a"
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                mt={6}
                w="full"
                size="lg"
                borderRadius="full"
                leftIcon={<Icon as={MessageCircle} boxSize={5} />}
              >
                Quero saber mais
              </Button>

              <Text mt={4} fontSize="xs" color="neutral.500" textAlign="center">
                Atendimento humano pelo WhatsApp. Sem compromisso.
              </Text>
            </Box>

            <VStack align="stretch" spacing={3} bg="brand.50" borderRadius="2xl" p={5} color="brand.900" mt={5}>
              {[
                'Roteiro personalizável',
                'Suporte antes e durante a viagem',
                'Condições explicadas sem letras miúdas',
              ].map((item) => (
                <HStack key={item} spacing={2}>
                  <Icon as={CheckCircle2} boxSize={4} />
                  <Text fontSize="sm">{item}</Text>
                </HStack>
              ))}
            </VStack>
          </Box>
        </Grid>
      </Container>
    </Box>
  );
}
