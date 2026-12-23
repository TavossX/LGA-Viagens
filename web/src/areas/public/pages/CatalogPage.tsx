import {
  Box,
  Button,
  Container,
  Flex,
  FormControl,
  FormLabel,
  Grid,
  Heading,
  HStack,
  Icon,
  Input,
  InputGroup,
  InputLeftElement,
  Select,
  SimpleGrid,
  Skeleton,
  Stack,
  Text,
  VStack,
} from '@chakra-ui/react';
import {
  ArrowLeft,
  ArrowRight,
  Compass,
  MessageCircle,
  Search,
  SlidersHorizontal,
} from 'lucide-react';
import { useEffect, useState, type FormEvent } from 'react';
import { getApiErrorMessage } from '../../../utils/apiError';
import { useDocumentMeta } from '../../../shared/hooks/useDocumentMeta';
import { getWhatsAppUrl } from '../../../shared/utils/whatsapp';
import { getPublicPackages } from '../api/packages';
import type { PublicPackageFilters, PublicPackageSummary } from '../api/types';
import DestinationImage from '../components/DestinationImage';
import PackageCard from '../components/PackageCard';
import { publicMedia } from '../utils/media';

const PAGE_SIZE = 9;

interface FilterForm {
  search: string;
  destination: string;
  minPrice: string;
  maxPrice: string;
  sort: NonNullable<PublicPackageFilters['sort']>;
}

const initialFilters: FilterForm = {
  search: '',
  destination: '',
  minPrice: '',
  maxPrice: '',
  sort: 'date_asc',
};

const whatsappUrl = getWhatsAppUrl(
  'Olá! Não encontrei o pacote que procurava no site e gostaria de ajuda com um roteiro personalizado.',
);

function toNumber(value: string): number | undefined {
  if (!value.trim()) {
    return undefined;
  }

  const parsed = Number(value.replace(',', '.'));
  return Number.isFinite(parsed) ? parsed : undefined;
}

function CustomTripCard() {
  return (
    <Box
      bg="brand.950"
      color="white"
      borderRadius="2xl"
      p={{ base: 6, md: 8 }}
      display="flex"
      flexDirection="column"
      justifyContent="space-between"
      minH="320px"
    >
      <Box>
        <Flex
          align="center"
          justify="center"
          boxSize={12}
          borderRadius="full"
          bg="whiteAlpha.100"
          color="sand.300"
        >
          <Icon as={Compass} boxSize={6} />
        </Flex>
        <Heading as="h3" mt={5} fontSize={{ base: '2xl', md: '3xl' }} lineHeight="1.1" color="white">
          Não encontrou o roteiro ideal?
        </Heading>
        <Text mt={3} color="whiteAlpha.700" lineHeight="tall">
          A LGA desenha a viagem a partir do seu destino, datas e orçamento.
        </Text>
      </Box>

      <Button
        as="a"
        href={whatsappUrl}
        target="_blank"
        rel="noopener noreferrer"
        mt={6}
        w="full"
        size="lg"
        borderRadius="full"
        bg="white"
        color="brand.950"
        _hover={{ bg: 'brand.50' }}
        leftIcon={<Icon as={MessageCircle} boxSize={5} />}
      >
        Pedir roteiro sob medida
      </Button>
    </Box>
  );
}

export default function CatalogPage() {
  useDocumentMeta(
    'Pacotes de viagem | LGA Viagens',
    'Explore os pacotes de viagem publicados pela LGA Viagens. Pesquise por destino, preço e data.',
  );

  const [form, setForm] = useState<FilterForm>(initialFilters);
  const [applied, setApplied] = useState<FilterForm>(initialFilters);
  const [page, setPage] = useState(1);
  const [packages, setPackages] = useState<PublicPackageSummary[]>([]);
  const [totalItems, setTotalItems] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const controller = new AbortController();

    setIsLoading(true);
    setError(null);

    getPublicPackages(
      {
        search: applied.search,
        destination: applied.destination,
        minPrice: toNumber(applied.minPrice),
        maxPrice: toNumber(applied.maxPrice),
        sort: applied.sort,
        page,
        pageSize: PAGE_SIZE,
      },
      controller.signal,
    )
      .then((result) => {
        setPackages(result.items);
        setTotalItems(result.totalItems);
        setTotalPages(result.totalPages);
      })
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
  }, [applied, page]);

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setPage(1);
    setApplied(form);
  }

  function handleSortChange(value: string) {
    const sort = value as FilterForm['sort'];
    setForm((current) => ({ ...current, sort }));
    setApplied((current) => ({ ...current, sort }));
    setPage(1);
  }

  function handleReset() {
    setForm(initialFilters);
    setApplied(initialFilters);
    setPage(1);
  }

  const hasFilters =
    Boolean(applied.search || applied.destination || applied.minPrice || applied.maxPrice) ||
    applied.sort !== initialFilters.sort;

  const showCustomCard = packages.length > 0 && packages.length < 3;
  const resultColumns = {
    base: 1,
    md: 2,
    xl: showCustomCard && packages.length === 1 ? 2 : 3,
  };

  return (
    <Box>
      <Box position="relative" overflow="hidden" bg="brand.950" color="white">
        <Box position="absolute" inset={0} className="public-image-frame">
          <DestinationImage
            src={publicMedia.catalog}
            alt="Ponte e cidade ao pôr do sol"
            loading="eager"
          />
        </Box>
        <Box
          position="absolute"
          inset={0}
          bgGradient="linear(to-r, rgba(0, 27, 61, 0.96) 0%, rgba(0, 27, 61, 0.72) 52%, rgba(0, 27, 61, 0.2) 100%)"
          pointerEvents="none"
        />

        <Container
          maxW="1280px"
          px={{ base: 5, md: 8 }}
          py={{ base: 14, md: 20 }}
          position="relative"
          zIndex={1}
        >
          <VStack align="flex-start" spacing={4} maxW="2xl">
            <HStack spacing={3}>
              <Box h="1px" w="10" bg="sand.300" />
              <Text
                fontSize="xs"
                fontWeight="700"
                letterSpacing="0.18em"
                textTransform="uppercase"
                color="sand.300"
              >
                Catálogo
              </Text>
            </HStack>
            <Heading
              as="h1"
              fontSize={{ base: '4xl', md: '6xl' }}
              lineHeight="1.02"
              color="white"
            >
              Encontre a sua próxima viagem
            </Heading>
            <Text fontSize={{ base: 'md', md: 'lg' }} color="whiteAlpha.800" lineHeight="tall">
              Pesquise por destino, refine pelo seu orçamento e conheça os detalhes de cada pacote.
            </Text>
          </VStack>
        </Container>
      </Box>

      <Container
        maxW="1280px"
        px={{ base: 5, md: 8 }}
        mt={{ base: -8, md: -10 }}
        position="relative"
        zIndex={2}
      >
        <Box
          as="form"
          onSubmit={handleSubmit}
          bg="white"
          borderWidth="1px"
          borderColor="blackAlpha.100"
          borderRadius="2xl"
          p={{ base: 5, md: 6 }}
          boxShadow="0 20px 50px rgba(0, 27, 61, 0.08)"
        >
          <Flex justify="space-between" align="center" gap={3} mb={5} flexWrap="wrap">
            <HStack spacing={2} color="neutral.700">
              <Icon as={SlidersHorizontal} boxSize={4} />
              <Text fontWeight="600">Filtros</Text>
            </HStack>
            {hasFilters && (
              <Button
                type="button"
                variant="ghost"
                size="sm"
                color="brand.800"
                borderRadius="full"
                _hover={{ bg: 'brand.50' }}
                onClick={handleReset}
              >
                Limpar filtros
              </Button>
            )}
          </Flex>

          <Grid
            templateColumns={{
              base: '1fr',
              md: 'repeat(2, minmax(0, 1fr))',
              xl: '2fr 1.2fr 0.9fr 0.9fr 1.1fr auto',
            }}
            gap={4}
            alignItems="end"
          >
            <FormControl>
              <FormLabel>Buscar</FormLabel>
              <InputGroup>
                <InputLeftElement pointerEvents="none" h="44px">
                  <Icon as={Search} color="neutral.400" />
                </InputLeftElement>
                <Input
                  h="44px"
                  value={form.search}
                  onChange={(event) => setForm((current) => ({ ...current, search: event.target.value }))}
                  placeholder="Pacote, cidade ou código"
                />
              </InputGroup>
            </FormControl>

            <FormControl>
              <FormLabel>Destino</FormLabel>
              <Input
                h="44px"
                value={form.destination}
                onChange={(event) =>
                  setForm((current) => ({ ...current, destination: event.target.value }))
                }
                placeholder="Ex.: Lisboa"
              />
            </FormControl>

            <FormControl>
              <FormLabel>Preço mínimo</FormLabel>
              <Input
                h="44px"
                type="number"
                min={0}
                inputMode="numeric"
                value={form.minPrice}
                onChange={(event) =>
                  setForm((current) => ({ ...current, minPrice: event.target.value }))
                }
                placeholder="R$ 0"
              />
            </FormControl>

            <FormControl>
              <FormLabel>Preço máximo</FormLabel>
              <Input
                h="44px"
                type="number"
                min={0}
                inputMode="numeric"
                value={form.maxPrice}
                onChange={(event) =>
                  setForm((current) => ({ ...current, maxPrice: event.target.value }))
                }
                placeholder="Sem limite"
              />
            </FormControl>

            <FormControl>
              <FormLabel>Ordenar por</FormLabel>
              <Select h="44px" value={form.sort} onChange={(event) => handleSortChange(event.target.value)}>
                <option value="date_asc">Data de saída</option>
                <option value="date_desc">Mais recentes</option>
                <option value="price_asc">Menor preço</option>
                <option value="price_desc">Maior preço</option>
              </Select>
            </FormControl>

            <Button
              type="submit"
              h="44px"
              px={6}
              borderRadius="full"
              bg="brand.800"
              color="white"
              _hover={{ bg: 'brand.700', transform: 'translateY(-1px)' }}
              _active={{ transform: 'translateY(0)' }}
              leftIcon={<Icon as={Search} boxSize={4} />}
              w={{ base: 'full', xl: 'auto' }}
            >
              Aplicar filtros
            </Button>
          </Grid>
        </Box>
      </Container>

      <Container maxW="1280px" px={{ base: 5, md: 8 }} py={{ base: 10, md: 14 }}>
        {!error && (
          <Flex mt={2} mb={6} align="center" justify="space-between" gap={3} flexWrap="wrap">
            <Text color="neutral.600" fontSize="sm">
              {isLoading ? 'Carregando pacotes...' : `${totalItems} pacote(s) encontrado(s)`}
            </Text>
            {hasFilters && !isLoading && (
              <Text fontSize="sm" color="neutral.500">
                Filtros ativos
              </Text>
            )}
          </Flex>
        )}

        {error ? (
          <Box bg="white" borderWidth="1px" borderColor="blackAlpha.100" borderRadius="2xl" p={8}>
            <Text color="red.600">{error}</Text>
            <Button
              mt={4}
              variant="outline"
              borderRadius="full"
              onClick={() => setApplied({ ...applied })}
            >
              Tentar novamente
            </Button>
          </Box>
        ) : isLoading ? (
          <SimpleGrid columns={{ base: 1, md: 2, xl: 3 }} spacing={6}>
            {Array.from({ length: PAGE_SIZE }).map((_, index) => (
              <Skeleton key={index} height="480px" borderRadius="2xl" />
            ))}
          </SimpleGrid>
        ) : packages.length === 0 ? (
          <Box
            bg="white"
            borderWidth="1px"
            borderColor="blackAlpha.100"
            borderRadius="2xl"
            p={{ base: 8, md: 12 }}
            textAlign="center"
          >
            <Flex
              align="center"
              justify="center"
              boxSize={14}
              borderRadius="full"
              bg="brand.50"
              color="brand.800"
              mx="auto"
            >
              <Icon as={Compass} boxSize={6} />
            </Flex>
            <Heading as="h2" size="lg" mt={5}>
              Nenhum pacote encontrado
            </Heading>
            <Text color="neutral.600" mt={2} maxW="lg" mx="auto">
              Tente outros filtros ou fale com a nossa equipe para um roteiro personalizado.
            </Text>
            <Stack direction={{ base: 'column', sm: 'row' }} justify="center" mt={6} spacing={3}>
              <Button variant="outline" borderRadius="full" onClick={handleReset}>
                Limpar filtros
              </Button>
              <Button
                as="a"
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                borderRadius="full"
                leftIcon={<Icon as={MessageCircle} boxSize={4} />}
              >
                Falar no WhatsApp
              </Button>
            </Stack>
          </Box>
        ) : (
          <>
            <SimpleGrid columns={resultColumns} spacing={6}>
              {packages.map((travelPackage) => (
                <PackageCard key={travelPackage.id} travelPackage={travelPackage} />
              ))}
              {showCustomCard && <CustomTripCard />}
            </SimpleGrid>

            {totalPages > 1 && (
              <Flex mt={10} align="center" justify="center" gap={4}>
                <Button
                  variant="outline"
                  borderRadius="full"
                  leftIcon={<Icon as={ArrowLeft} boxSize={4} />}
                  isDisabled={page <= 1 || isLoading}
                  onClick={() => setPage((current) => Math.max(1, current - 1))}
                >
                  Anterior
                </Button>
                <Text fontSize="sm" color="neutral.600">
                  Página {page} de {totalPages}
                </Text>
                <Button
                  variant="outline"
                  borderRadius="full"
                  rightIcon={<Icon as={ArrowRight} boxSize={4} />}
                  isDisabled={page >= totalPages || isLoading}
                  onClick={() => setPage((current) => Math.min(totalPages, current + 1))}
                >
                  Próxima
                </Button>
              </Flex>
            )}
          </>
        )}
      </Container>
    </Box>
  );
}
