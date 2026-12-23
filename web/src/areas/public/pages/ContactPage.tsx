import {
  Box,
  Button,
  Container,
  Flex,
  Grid,
  Heading,
  HStack,
  Icon,
  SimpleGrid,
  Text,
  VStack,
} from '@chakra-ui/react';
import { CalendarDays, Compass, MessageCircle, ShieldCheck } from 'lucide-react';
import { Link as RouterLink } from 'react-router-dom';
import { useDocumentMeta } from '../../../shared/hooks/useDocumentMeta';
import { getWhatsAppUrl, isWhatsAppConfigured } from '../../../shared/utils/whatsapp';
import DestinationImage from '../components/DestinationImage';
import { publicMedia } from '../utils/media';

const whatsappUrl = getWhatsAppUrl(
  'Olá! Vim pelo site da LGA Viagens e gostaria de falar com um consultor sobre a minha viagem.',
);

const channels = [
  {
    icon: MessageCircle,
    title: 'WhatsApp',
    description: 'O caminho mais rápido para tirar dúvidas e receber uma cotação.',
  },
  {
    icon: CalendarDays,
    title: 'Planejamento',
    description: 'Conte as datas e o destino. Montamos o roteiro com calma.',
  },
  {
    icon: Compass,
    title: 'Roteiro sob medida',
    description: 'Pacotes fechados ou viagens desenhadas do zero para o seu perfil.',
  },
  {
    icon: ShieldCheck,
    title: 'Compra segura',
    description: 'Informações claras sobre valores, condições e cancelamento.',
  },
];

export default function ContactPage() {
  useDocumentMeta(
    'Contato | LGA Viagens',
    'Fale com a equipe da LGA Viagens pelo WhatsApp e comece a planejar a sua próxima viagem.',
  );

  return (
    <Box>
      <Box bg="brand.950" color="white" position="relative" overflow="hidden">
        <Grid
          templateColumns={{ base: '1fr', lg: '1.1fr 0.9fr' }}
          minH={{ base: 'auto', lg: '560px' }}
        >
          <Container
            maxW="1280px"
            px={{ base: 5, md: 8 }}
            py={{ base: 16, md: 24 }}
            position="relative"
            zIndex={1}
          >
            <VStack align="flex-start" spacing={5} maxW="2xl">
              <HStack spacing={3}>
                <Box h="1px" w="10" bg="sand.300" />
                <Text
                  fontSize="xs"
                  fontWeight="700"
                  letterSpacing="0.18em"
                  textTransform="uppercase"
                  color="sand.300"
                >
                  Contato
                </Text>
              </HStack>

              <Heading as="h1" fontSize={{ base: '4xl', md: '6xl' }} lineHeight="1.02">
                Vamos planejar a sua viagem?
              </Heading>

              <Text
                fontSize={{ base: 'md', md: 'lg' }}
                color="whiteAlpha.800"
                lineHeight="tall"
              >
                Nossa equipe atende pelo WhatsApp para entender o seu momento e apresentar as
                melhores opções de pacote.
              </Text>

              <Flex gap={3} wrap="wrap">
                <Button
                  as="a"
                  href={whatsappUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  size="lg"
                  borderRadius="full"
                  bg="white"
                  color="brand.950"
                  _hover={{ bg: 'brand.50', transform: 'translateY(-1px)' }}
                  _active={{ transform: 'translateY(0)' }}
                  leftIcon={<Icon as={MessageCircle} boxSize={5} />}
                >
                  Falar no WhatsApp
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

              {!isWhatsAppConfigured && (
                <Text fontSize="xs" color="whiteAlpha.600">
                  O número oficial será configurado pela agência. Enquanto isso, o link abre o
                  WhatsApp com a mensagem pronta.
                </Text>
              )}
            </VStack>
          </Container>

          <Box className="public-image-frame" minH={{ base: '280px', lg: 'auto' }}>
            <DestinationImage
              src={publicMedia.contact}
              alt="Viajante com mochila contemplando uma paisagem"
              loading="eager"
            />
          </Box>
        </Grid>
      </Box>

      <Container maxW="1280px" px={{ base: 5, md: 8 }} py={{ base: 16, md: 24 }}>
        <SimpleGrid columns={{ base: 1, md: 2 }} spacing={6}>
          {channels.map((channel) => (
            <Flex
              key={channel.title}
              gap={4}
              bg="white"
              borderWidth="1px"
              borderColor="blackAlpha.100"
              borderRadius="2xl"
              p={6}
              align="flex-start"
            >
              <Flex
                align="center"
                justify="center"
                boxSize={12}
                borderRadius="full"
                bg="brand.50"
                color="brand.800"
                flexShrink={0}
              >
                <Icon as={channel.icon} boxSize={5} />
              </Flex>
              <VStack align="flex-start" spacing={1}>
                <Heading as="h3" size="md">
                  {channel.title}
                </Heading>
                <Text fontSize="sm" color="neutral.600">
                  {channel.description}
                </Text>
              </VStack>
            </Flex>
          ))}
        </SimpleGrid>

        <Flex
          mt={10}
          direction={{ base: 'column', md: 'row' }}
          align={{ base: 'flex-start', md: 'center' }}
          justify="space-between"
          gap={5}
          bg="sand.50"
          borderRadius="2xl"
          p={{ base: 6, md: 8 }}
        >
          <Box>
            <Heading as="h3" size="md" color="brand.900">
              Prefere ver as opções primeiro?
            </Heading>
            <Text mt={2} color="brand.800">
              Explore os pacotes publicados e envie aquele que mais combina com você.
            </Text>
          </Box>
          <Button
            as={RouterLink}
            to="/pacotes"
            borderRadius="full"
            bg="brand.800"
            color="white"
            _hover={{ bg: 'brand.700', transform: 'translateY(-1px)' }}
            _active={{ transform: 'translateY(0)' }}
          >
            Abrir catálogo
          </Button>
        </Flex>
      </Container>
    </Box>
  );
}
