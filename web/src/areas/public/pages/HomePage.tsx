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
  ArrowRight,
  ArrowUpRight,
  CalendarDays,
  CheckCircle2,
  ChevronDown,
  Compass,
  MapPin,
  MessageCircle,
  ShieldCheck,
  Sparkles,
  Users,
} from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link as RouterLink } from 'react-router-dom';
import { getApiErrorMessage } from '../../../utils/apiError';
import { formatCurrency, formatPeriod } from '../../../utils/format';
import { useDocumentMeta } from '../../../shared/hooks/useDocumentMeta';
import { getWhatsAppUrl } from '../../../shared/utils/whatsapp';
import { getPublicPackages } from '../api/packages';
import type { PublicPackageSummary } from '../api/types';
import DestinationImage from '../components/DestinationImage';
import PackageCard from '../components/PackageCard';
import SectionIntro from '../components/SectionIntro';
import { getPackageImage, publicMedia } from '../utils/media';
import { getDurationInDays } from '../utils/package';

const whatsappUrl = getWhatsAppUrl(
  'Olá! Vim pelo site da LGA Viagens e gostaria de ajuda para escolher meu próximo destino.',
);

const services = [
  {
    icon: Compass,
    title: 'Roteiros sob medida',
    description:
      'Cada viagem é desenhada a partir do seu ritmo, orçamento e interesses — sem roteiro de prateleira.',
    image: publicMedia.travelDesign,
    alt: 'Mapa, caderno e câmera sobre uma mesa de planejamento',
    items: [
      'Roteiro 100% personalizado',
      'Curadoria de hospedagens e passeios',
      'Ajustes até o embarque',
    ],
  },
  {
    icon: ShieldCheck,
    title: 'Acompanhamento real',
    description:
      'Uma equipe próxima antes, durante e depois da viagem, para você cuidar só de aproveitar.',
    image: publicMedia.accompaniment,
    alt: 'Viajante observando uma paisagem de montanha',
    items: ['Consultor dedicado', 'Documentação conferida', 'Suporte durante o percurso'],
  },
];

const steps = [
  {
    icon: MessageCircle,
    title: 'Conversa inicial',
    description: 'Entendemos seu perfil, datas, orçamento e o que faz a viagem valer a pena.',
  },
  {
    icon: CalendarDays,
    title: 'Roteiro e cotação',
    description: 'Montamos o pacote com hospedagem, passeios, transfers e o que fizer sentido.',
  },
  {
    icon: CheckCircle2,
    title: 'Viagem acompanhada',
    description: 'Você recebe tudo organizado e conta com suporte durante todo o percurso.',
  },
];

function HeroPackageCard({ travelPackage }: { travelPackage: PublicPackageSummary }) {
  const duration = getDurationInDays(travelPackage.startDate, travelPackage.endDate);

  return (
    <Box
      bg="white"
      borderRadius="2xl"
      p={{ base: 5, md: 6 }}
      boxShadow="0 24px 80px rgba(0, 27, 61, 0.35)"
    >
      <HStack justify="space-between" align="center">
        <Text fontSize="xs" fontWeight="700" letterSpacing="0.16em" color="sand.700">
          PRÓXIMA SAÍDA
        </Text>
        <Badge bg="brand.50" color="brand.800">
          {travelPackage.country}
        </Badge>
      </HStack>

      <Text mt={4} fontSize="2xl" fontWeight="700" color="neutral.900" lineHeight="1.15">
        {travelPackage.title}
      </Text>

      <HStack mt={3} spacing={1.5} color="neutral.600" fontSize="sm">
        <Icon as={MapPin} boxSize={4} />
        <Text>{travelPackage.destination}</Text>
        <Text color="neutral.300">·</Text>
        <Text>{duration} dias</Text>
      </HStack>

      <HStack mt={1.5} spacing={1.5} color="neutral.600" fontSize="sm">
        <Icon as={CalendarDays} boxSize={4} />
        <Text>{formatPeriod(travelPackage.startDate, travelPackage.endDate)}</Text>
      </HStack>

      <Divider my={5} borderColor="blackAlpha.100" />

      <Flex align="flex-end" justify="space-between" gap={4}>
        <Box>
          <Text fontSize="xs" color="neutral.500">
            A partir de
          </Text>
          <Text fontSize="2xl" fontWeight="700" color="brand.800" lineHeight="1.1">
            {formatCurrency(travelPackage.basePrice, travelPackage.currency)}
          </Text>
          <Text fontSize="xs" color="neutral.500">
            por pessoa
          </Text>
        </Box>
        <Button
          as={RouterLink}
          to={`/pacotes/${travelPackage.slug}`}
          size="sm"
          borderRadius="full"
          bg="brand.800"
          color="white"
          _hover={{ bg: 'brand.700', transform: 'translateY(-1px)' }}
          _active={{ transform: 'translateY(0)' }}
          rightIcon={<Icon as={ArrowUpRight} boxSize={4} />}
        >
          Ver pacote
        </Button>
      </Flex>
    </Box>
  );
}

function FeaturedPackageCard({ travelPackage }: { travelPackage: PublicPackageSummary }) {
  const duration = getDurationInDays(travelPackage.startDate, travelPackage.endDate);

  return (
    <Box
      bg="neutral.50"
      borderWidth="1px"
      borderColor="blackAlpha.100"
      borderRadius="2xl"
      overflow="hidden"
      transition="box-shadow 0.3s ease"
      _hover={{ boxShadow: '0 24px 60px rgba(0, 27, 61, 0.1)' }}
    >
      <Grid templateColumns={{ base: '1fr', lg: '1.05fr 0.95fr' }}>
        <Box
          as={RouterLink}
          to={`/pacotes/${travelPackage.slug}`}
          aria-label={`Ver detalhes de ${travelPackage.title}`}
          className="public-image-frame"
          position="relative"
          minH={{ base: '260px', md: '420px' }}
          bg="brand.900"
        >
          <DestinationImage
            src={getPackageImage(travelPackage, 'detail')}
            alt={`Destino ${travelPackage.destination}`}
            fallbackLabel={travelPackage.destination}
          />
          <Badge
            position="absolute"
            top={5}
            left={5}
            bg="rgba(255, 255, 255, 0.92)"
            color="brand.900"
            px={3}
            py={1}
            backdropFilter="blur(8px)"
          >
            {travelPackage.country}
          </Badge>
        </Box>

        <Flex direction="column" justify="center" p={{ base: 6, md: 10 }}>
          <HStack spacing={1.5} color="brand.700" fontSize="sm" fontWeight="600">
            <Icon as={MapPin} boxSize={4} />
            <Text>{travelPackage.destination}</Text>
          </HStack>

          <Heading as="h3" mt={3} fontSize={{ base: '3xl', md: '4xl' }} lineHeight="1.05">
            {travelPackage.title}
          </Heading>

          <Text mt={4} color="neutral.600" fontSize={{ base: 'md', md: 'lg' }} lineHeight="tall">
            Uma saída de {duration} dias para {travelPackage.destination}, com roteiro organizado
            pela LGA do primeiro ao último dia.
          </Text>

          <HStack mt={6} spacing={6} color="neutral.600" fontSize="sm" flexWrap="wrap" rowGap={2}>
            <HStack spacing={1.5}>
              <Icon as={CalendarDays} boxSize={4} />
              <Text>{formatPeriod(travelPackage.startDate, travelPackage.endDate)}</Text>
            </HStack>
            <HStack spacing={1.5}>
              <Icon as={Users} boxSize={4} />
              <Text>Até {travelPackage.capacity} viajantes</Text>
            </HStack>
          </HStack>

          <Divider my={6} borderColor="blackAlpha.100" />

          <Flex align="flex-end" justify="space-between" gap={4} flexWrap="wrap">
            <Box>
              <Text fontSize="xs" color="neutral.500">
                A partir de
              </Text>
              <Text fontSize="3xl" fontWeight="700" color="brand.800" lineHeight="1.1">
                {formatCurrency(travelPackage.basePrice, travelPackage.currency)}
              </Text>
              <Text fontSize="xs" color="neutral.500">
                por pessoa
              </Text>
            </Box>
            <Button
              as={RouterLink}
              to={`/pacotes/${travelPackage.slug}`}
              size="lg"
              borderRadius="full"
              bg="brand.800"
              color="white"
              _hover={{ bg: 'brand.700', transform: 'translateY(-1px)' }}
              _active={{ transform: 'translateY(0)' }}
              rightIcon={<Icon as={ArrowRight} boxSize={4} />}
            >
              Ver detalhes
            </Button>
          </Flex>
        </Flex>
      </Grid>
    </Box>
  );
}

export default function HomePage() {
  useDocumentMeta(
    'LGA Viagens — pacotes e roteiros sob medida',
    'Pacotes de viagem, roteiros personalizados e acompanhamento real do primeiro roteiro ao retorno. Conheça a LGA Viagens.',
  );

  const [packages, setPackages] = useState<PublicPackageSummary[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const controller = new AbortController();

    setIsLoading(true);
    setError(null);

    getPublicPackages({ page: 1, pageSize: 3, sort: 'date_asc' }, controller.signal)
      .then((result) => setPackages(result.items))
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
  }, []);

  const featuredPackage = packages[0];
  const otherPackages = packages.slice(1);
  const heroImage = featuredPackage
    ? getPackageImage(featuredPackage, 'hero')
    : publicMedia.catalog;
  const heroAlt = featuredPackage
    ? `Vista de ${featuredPackage.destination}`
    : 'Cidade e ponte ao pôr do sol';

  return (
    <Box>
      <Box
        as="section"
        aria-labelledby="home-hero-title"
        position="relative"
        overflow="hidden"
        bg="brand.950"
        minH={{ base: 'calc(100svh - 64px)', md: 'calc(100vh - 80px)' }}
        display="flex"
        alignItems="center"
      >
        <Box position="absolute" inset={0} className="public-image-frame">
          <DestinationImage src={heroImage} alt={heroAlt} loading="eager" />
        </Box>
        <Box
          position="absolute"
          inset={0}
          bgGradient="linear(to-r, rgba(0, 27, 61, 0.96) 0%, rgba(0, 27, 61, 0.82) 38%, rgba(0, 27, 61, 0.18) 78%, rgba(0, 27, 61, 0.08) 100%)"
          pointerEvents="none"
        />
        <Box
          position="absolute"
          inset={0}
          bgGradient="linear(to-t, rgba(0, 27, 61, 0.72) 0%, transparent 45%)"
          pointerEvents="none"
        />

        <Container maxW="1280px" px={{ base: 5, md: 8 }} position="relative" zIndex={1} py={{ base: 16, md: 20 }}>
          <Grid
            templateColumns={{ base: '1fr', lg: 'minmax(0, 7fr) minmax(0, 4fr)' }}
            gap={{ base: 12, lg: 8 }}
            alignItems={{ base: 'start', lg: 'end' }}
          >
            <VStack align="flex-start" spacing={{ base: 6, md: 8 }} maxW="3xl">
              <Text
                fontSize="xs"
                fontWeight="700"
                letterSpacing="0.18em"
                textTransform="uppercase"
                color="sand.300"
              >
                Pacotes e roteiros sob medida
              </Text>
              <Box h="1px" w="10" bg="sand.300" />

              <Heading
                as="h1"
                id="home-hero-title"
                className="public-enter public-enter-delay-1"
                fontSize={{ base: '4xl', md: '6xl', xl: '7xl' }}
                lineHeight="0.98"
                color="white"
                fontWeight="700"
              >
                A sua próxima viagem começa com uma{' '}
                <Text as="span" color="brand.200">
                  boa conversa.
                </Text>
              </Heading>

              <Text
                className="public-enter public-enter-delay-2"
                fontSize={{ base: 'lg', md: 'xl' }}
                lineHeight="tall"
                color="whiteAlpha.800"
                maxW="2xl"
              >
                Pacotes completos, roteiros desenhados do zero e uma equipe que acompanha cada
                detalhe — antes, durante e depois da viagem.
              </Text>

              <Flex className="public-enter public-enter-delay-2" gap={3} wrap="wrap">
                <Button
                  as={RouterLink}
                  to="/pacotes"
                  size="lg"
                  bg="white"
                  color="brand.950"
                  borderRadius="full"
                  _hover={{ bg: 'brand.50', transform: 'translateY(-1px)' }}
                  _active={{ transform: 'translateY(0)' }}
                  rightIcon={<Icon as={ArrowRight} boxSize={5} />}
                >
                  Explorar pacotes
                </Button>
                <Button
                  as="a"
                  href={whatsappUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  size="lg"
                  variant="outline"
                  color="white"
                  borderColor="whiteAlpha.400"
                  bg="whiteAlpha.100"
                  backdropFilter="blur(8px)"
                  borderRadius="full"
                  _hover={{ bg: 'whiteAlpha.200' }}
                  leftIcon={<Icon as={MessageCircle} boxSize={5} />}
                >
                  Falar no WhatsApp
                </Button>
              </Flex>

              <HStack
                className="public-enter public-enter-delay-3"
                spacing={{ base: 5, md: 8 }}
                flexWrap="wrap"
                rowGap={3}
              >
                {['Atendimento humano', 'Roteiros flexíveis', 'Suporte na viagem'].map((item) => (
                  <HStack key={item} spacing={2} color="whiteAlpha.800" fontSize="sm">
                    <Icon as={CheckCircle2} boxSize={4} color="brand.200" />
                    <Text>{item}</Text>
                  </HStack>
                ))}
              </HStack>
            </VStack>

            <Box
              className="public-enter public-enter-delay-2"
              display={{ base: 'none', lg: 'block' }}
              justifySelf={{ lg: 'end' }}
              w="full"
              maxW={{ lg: '380px' }}
            >
              {featuredPackage ? (
                <HeroPackageCard travelPackage={featuredPackage} />
              ) : (
                <Box
                  bg="whiteAlpha.100"
                  borderWidth="1px"
                  borderColor="whiteAlpha.200"
                  borderRadius="2xl"
                  p={6}
                  color="white"
                  backdropFilter="blur(10px)"
                >
                  <Text fontSize="xs" fontWeight="700" letterSpacing="0.16em" color="sand.300">
                    CATÁLOGO
                  </Text>
                  <Text mt={3} fontSize="xl" fontWeight="700">
                    Novas saídas em preparação.
                  </Text>
                  <Text mt={2} fontSize="sm" color="whiteAlpha.700">
                    Fale com a equipe para montar um roteiro sob medida.
                  </Text>
                  <Button
                    as="a"
                    href={whatsappUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    mt={5}
                    size="sm"
                    borderRadius="full"
                    bg="white"
                    color="brand.950"
                    leftIcon={<Icon as={MessageCircle} boxSize={4} />}
                  >
                    Falar no WhatsApp
                  </Button>
                </Box>
              )}
            </Box>
          </Grid>
        </Container>

        <Flex
          position="absolute"
          bottom={6}
          left="50%"
          transform="translateX(-50%)"
          align="center"
          gap={2}
          color="whiteAlpha.700"
          display={{ base: 'none', md: 'flex' }}
        >
          <Text fontSize="xs" letterSpacing="0.18em" textTransform="uppercase">
            Explore
          </Text>
          <Icon as={ChevronDown} boxSize={4} />
        </Flex>
      </Box>

      <Box as="section" aria-labelledby="services-title" bg="sand.50" py={{ base: 16, md: 24 }}>
        <Container maxW="1280px" px={{ base: 5, md: 8 }}>
            <SectionIntro
              title="Do roteiro ao retorno, tudo conversado."
              description="Menos improviso, mais cuidado. A LGA combina curadoria de verdade com uma equipe que responde e acompanha cada etapa."
              titleId="services-title"
              action={
                <Button
                  as={RouterLink}
                  to="/contato"
                  variant="outline"
                  borderColor="neutral.300"
                  color="brand.800"
                  borderRadius="full"
                  _hover={{ bg: 'white', borderColor: 'brand.800' }}
                  rightIcon={<Icon as={ArrowRight} boxSize={4} />}
                  w={{ base: 'full', md: 'auto' }}
                >
                  Falar com a equipe
                </Button>
              }
            />

            <SimpleGrid columns={{ base: 1, lg: 2 }} spacing={{ base: 6, lg: 8 }}>
              {services.map((service) => (
              <Box
                key={service.title}
                bg="white"
                borderWidth="1px"
                borderColor="blackAlpha.100"
                borderRadius="2xl"
                overflow="hidden"
                transition="transform 0.3s ease, box-shadow 0.3s ease"
                _hover={{ transform: 'translateY(-4px)', boxShadow: '0 24px 60px rgba(0, 27, 61, 0.1)' }}
              >
                <Box className="public-image-frame" aspectRatio="16 / 9" bg="brand.900">
                  <DestinationImage src={service.image} alt={service.alt} />
                </Box>

                <Box p={{ base: 6, md: 8 }}>
                  <HStack justify="space-between" align="flex-start" gap={4}>
                    <Heading as="h3" fontSize={{ base: '2xl', md: '3xl' }} lineHeight="1.1">
                      {service.title}
                    </Heading>
                    <Flex
                      align="center"
                      justify="center"
                      boxSize={11}
                      borderRadius="full"
                      bg="brand.50"
                      color="brand.800"
                      flexShrink={0}
                    >
                      <Icon as={service.icon} boxSize={5} />
                    </Flex>
                  </HStack>

                  <Text mt={3} color="neutral.600" lineHeight="tall">
                    {service.description}
                  </Text>

                  <VStack align="stretch" spacing={2} mt={6}>
                    {service.items.map((item) => (
                      <HStack key={item} spacing={2.5}>
                        <Icon as={CheckCircle2} boxSize={4} color="brand.600" />
                        <Text fontSize="sm" color="neutral.700">
                          {item}
                        </Text>
                      </HStack>
                    ))}
                  </VStack>
                </Box>
              </Box>
            ))}
          </SimpleGrid>
        </Container>
      </Box>

      <Box as="section" aria-labelledby="packages-title" bg="white" py={{ base: 16, md: 24 }}>
        <Container maxW="1280px" px={{ base: 5, md: 8 }}>
          <SectionIntro
            eyebrow="Próximas saídas"
            title="Pacotes em destaque"
            description="Uma seleção de viagens prontas para embarcar, com roteiro organizado e acompanhamento da LGA."
            titleId="packages-title"
            action={
              <Button
                as={RouterLink}
                to="/pacotes"
                variant="ghost"
                color="brand.800"
                borderRadius="full"
                _hover={{ bg: 'brand.50' }}
                rightIcon={<Icon as={ArrowRight} boxSize={4} />}
              >
                Ver todos os pacotes
              </Button>
            }
          />

          {error ? (
            <Box bg="white" borderWidth="1px" borderColor="blackAlpha.100" borderRadius="2xl" p={8}>
              <Text color="red.600">{error}</Text>
              <Button
                as="a"
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                mt={4}
                borderRadius="full"
                leftIcon={<Icon as={MessageCircle} boxSize={4} />}
              >
                Falar com a equipe
              </Button>
            </Box>
          ) : isLoading ? (
            <Skeleton height={{ base: '320px', md: '420px' }} borderRadius="2xl" />
          ) : packages.length === 0 ? (
            <Flex
              direction={{ base: 'column', md: 'row' }}
              bg="brand.950"
              color="white"
              borderRadius="2xl"
              overflow="hidden"
            >
              <Box flex="1" p={{ base: 8, md: 12 }}>
                <Icon as={Sparkles} boxSize={7} color="sand.300" />
                <Heading as="h3" mt={5} fontSize={{ base: '2xl', md: '3xl' }} color="white">
                  Novas viagens em breve
                </Heading>
                <Text mt={3} color="whiteAlpha.700" maxW="xl">
                  Estamos preparando as próximas saídas. Enquanto isso, fale com a nossa equipe para
                  montar um roteiro personalizado.
                </Text>
                <Button
                  as="a"
                  href={whatsappUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  mt={6}
                  borderRadius="full"
                  bg="white"
                  color="brand.950"
                  leftIcon={<Icon as={MessageCircle} boxSize={4} />}
                >
                  Falar no WhatsApp
                </Button>
              </Box>
              <Box className="public-image-frame" flex="1" minH={{ base: '240px', md: '320px' }}>
                <DestinationImage
                  src={publicMedia.catalog}
                  alt="Cidade europeia ao pôr do sol"
                />
              </Box>
            </Flex>
          ) : (
            <VStack align="stretch" spacing={8}>
              <FeaturedPackageCard travelPackage={packages[0]} />
              {otherPackages.length > 0 && (
                <SimpleGrid columns={{ base: 1, md: 2, lg: 3 }} spacing={6}>
                  {otherPackages.map((travelPackage) => (
                    <PackageCard key={travelPackage.id} travelPackage={travelPackage} />
                  ))}
                </SimpleGrid>
              )}
            </VStack>
          )}
        </Container>
      </Box>

      <Box as="section" aria-labelledby="custom-title" bg="brand.950" color="white" py={{ base: 16, md: 20 }}>
        <Container maxW="1280px" px={{ base: 5, md: 8 }}>
          <Grid
            templateColumns={{ base: '1fr', lg: '1fr 1fr' }}
            gap={{ base: 10, lg: 16 }}
            alignItems="center"
          >
            <VStack align="flex-start" spacing={6}>
              <Text
                fontSize="xs"
                fontWeight="700"
                letterSpacing="0.18em"
                textTransform="uppercase"
                color="sand.300"
              >
                Roteiros sob medida
              </Text>
              <Heading
                as="h2"
                id="custom-title"
                fontSize={{ base: '3xl', md: '5xl' }}
                lineHeight="1.04"
                color="white"
              >
                Se o pacote pronto não couber, a gente desenha a viagem.
              </Heading>
              <Text color="whiteAlpha.700" fontSize={{ base: 'md', md: 'lg' }} lineHeight="tall">
                Conte o destino, as datas e o que faz a viagem valer a pena. A LGA monta o roteiro
                com hospedagem, passeios e transfers no seu ritmo.
              </Text>

              <VStack align="stretch" spacing={3}>
                {[
                  'Roteiro desenhado do zero',
                  'Curadoria de experiências',
                  'Acompanhamento antes e durante',
                ].map((item) => (
                  <HStack key={item} spacing={2.5}>
                    <Icon as={CheckCircle2} boxSize={4} color="sand.300" />
                    <Text fontSize="sm" color="whiteAlpha.800">
                      {item}
                    </Text>
                  </HStack>
                ))}
              </VStack>

              <Flex gap={3} wrap="wrap">
                <Button
                  as="a"
                  href={whatsappUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  size="lg"
                  bg="white"
                  color="brand.950"
                  borderRadius="full"
                  _hover={{ bg: 'brand.50', transform: 'translateY(-1px)' }}
                  _active={{ transform: 'translateY(0)' }}
                  leftIcon={<Icon as={MessageCircle} boxSize={5} />}
                >
                  Começar conversa
                </Button>
                <Button
                  as={RouterLink}
                  to="/pacotes"
                  size="lg"
                  variant="outline"
                  color="white"
                  borderColor="whiteAlpha.300"
                  borderRadius="full"
                  _hover={{ bg: 'whiteAlpha.100' }}
                >
                  Ver pacotes
                </Button>
              </Flex>
            </VStack>

            <Box
              className="public-image-frame"
              borderRadius="2xl"
              overflow="hidden"
              minH={{ base: '300px', lg: '560px' }}
            >
              <DestinationImage
                src={publicMedia.customTrip}
                alt="Casas brancas e mar azul em Santorini"
              />
            </Box>
          </Grid>
        </Container>
      </Box>

      <Box as="section" aria-labelledby="steps-title" bg="white" py={{ base: 16, md: 24 }}>
        <Container maxW="1280px" px={{ base: 5, md: 8 }}>
          <SectionIntro
            eyebrow="Como funciona"
            title="Três passos, uma viagem bem cuidada."
            description="Sem burocracia e sem letras miúdas: você conversa, a gente organiza e acompanha."
            titleId="steps-title"
          />

          <SimpleGrid columns={{ base: 1, md: 3 }} spacing={{ base: 8, md: 10 }}>
            {steps.map((step, index) => (
              <Box key={step.title} borderTopWidth="2px" borderColor="brand.800" pt={6}>
                <HStack justify="space-between" align="flex-start">
                  <Text fontSize="sm" fontWeight="700" color="sand.700">
                    0{index + 1}
                  </Text>
                  <Icon as={step.icon} boxSize={5} color="brand.700" />
                </HStack>
                <Heading as="h3" mt={5} fontSize="2xl">
                  {step.title}
                </Heading>
                <Text mt={2} color="neutral.600" lineHeight="tall">
                  {step.description}
                </Text>
              </Box>
            ))}
          </SimpleGrid>
        </Container>
      </Box>

      <Box
        as="section"
        aria-labelledby="closing-title"
        position="relative"
        overflow="hidden"
        bg="brand.950"
        py={{ base: 20, md: 28 }}
      >
        <Box position="absolute" inset={0} className="public-image-frame">
          <DestinationImage src={publicMedia.closing} alt="Praia ao pôr do sol" />
        </Box>
        <Box position="absolute" inset={0} bg="rgba(0, 27, 61, 0.66)" pointerEvents="none" />

        <Container maxW="1280px" px={{ base: 5, md: 8 }} position="relative" zIndex={1}>
          <VStack align="center" textAlign="center" spacing={6} maxW="3xl" mx="auto">
            <Text
              fontSize="xs"
              fontWeight="700"
              letterSpacing="0.18em"
              textTransform="uppercase"
              color="sand.300"
            >
              Pronto para a próxima viagem?
            </Text>
            <Heading
              as="h2"
              id="closing-title"
              fontSize={{ base: '3xl', md: '5xl' }}
              lineHeight="1.05"
              color="white"
            >
              Conte o destino. A gente cuida do resto.
            </Heading>
            <Text color="whiteAlpha.800" fontSize={{ base: 'md', md: 'lg' }} maxW="2xl">
              Atendimento humano pelo WhatsApp, sem compromisso. A sua próxima viagem começa com
              uma conversa.
            </Text>
            <Button
              as="a"
              href={whatsappUrl}
              target="_blank"
              rel="noopener noreferrer"
              size="lg"
              bg="white"
              color="brand.950"
              borderRadius="full"
              _hover={{ bg: 'brand.50', transform: 'translateY(-1px)' }}
              _active={{ transform: 'translateY(0)' }}
              leftIcon={<Icon as={MessageCircle} boxSize={5} />}
            >
              Falar com um consultor
            </Button>
          </VStack>
        </Container>
      </Box>
    </Box>
  );
}
