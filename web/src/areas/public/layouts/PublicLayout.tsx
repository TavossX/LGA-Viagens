import {
  Box,
  Button,
  Container,
  Divider,
  Flex,
  Grid,
  HStack,
  Icon,
  IconButton,
  Image,
  Text,
  VStack,
} from '@chakra-ui/react';
import { ArrowUpRight, Menu as MenuIcon, MessageCircle, X } from 'lucide-react';
import { useState } from 'react';
import { Link as RouterLink, NavLink, Outlet } from 'react-router-dom';
import { getWhatsAppUrl } from '../../../shared/utils/whatsapp';

const navigation = [
  { label: 'Início', to: '/' },
  { label: 'Pacotes', to: '/pacotes' },
  { label: 'Contato', to: '/contato' },
];

const legalLinks = [
  { label: 'Política de Privacidade', href: '/legal/politica-de-privacidade.html' },
  { label: 'Termos de Uso', href: '/legal/termos-de-uso.html' },
  { label: 'Cookies', href: '/legal/politica-de-cookies.html' },
  { label: 'Cancelamento e Reembolso', href: '/legal/reembolso.html' },
  { label: 'Acessibilidade', href: '/legal/acessibilidade.html' },
];

const whatsappUrl = getWhatsAppUrl(
  'Olá! Vim pelo site da LGA Viagens e gostaria de ajuda para planejar minha viagem.',
);

const currentYear = new Date().getFullYear();

function DesktopNav() {
  return (
    <HStack as="nav" aria-label="Navegação principal" spacing={8} display={{ base: 'none', lg: 'flex' }}>
      {navigation.map((item) => (
        <NavLink key={item.to} to={item.to} end={item.to === '/'}>
          {({ isActive }) => (
            <Text
              py={1}
              borderBottomWidth="2px"
              borderColor={isActive ? 'brand.800' : 'transparent'}
              fontSize="sm"
              fontWeight="600"
              color={isActive ? 'brand.800' : 'neutral.700'}
              _hover={{ color: 'brand.800' }}
              transition="color 0.2s ease, border-color 0.2s ease"
            >
              {item.label}
            </Text>
          )}
        </NavLink>
      ))}
    </HStack>
  );
}

function MobileNav({ onNavigate }: { onNavigate: () => void }) {
  return (
    <VStack align="stretch" spacing={1}>
      {navigation.map((item) => (
        <NavLink key={item.to} to={item.to} end={item.to === '/'} onClick={onNavigate}>
          {({ isActive }) => (
            <Flex
              align="center"
              justify="space-between"
              px={3}
              py={3}
              borderRadius="lg"
              bg={isActive ? 'brand.50' : 'transparent'}
              color={isActive ? 'brand.800' : 'neutral.800'}
              _hover={{ bg: 'brand.50', color: 'brand.800' }}
            >
              <Text fontSize="lg" fontWeight="600">
                {item.label}
              </Text>
              <Icon as={ArrowUpRight} boxSize={4} />
            </Flex>
          )}
        </NavLink>
      ))}
      <Button
        as="a"
        href={whatsappUrl}
        target="_blank"
        rel="noopener noreferrer"
        mt={3}
        w="full"
        size="lg"
        leftIcon={<Icon as={MessageCircle} boxSize={5} />}
        borderRadius="full"
        bg="brand.800"
        color="white"
        _hover={{ bg: 'brand.700' }}
        onClick={onNavigate}
      >
        Planejar viagem
      </Button>
    </VStack>
  );
}

export default function PublicLayout() {
  const [isMenuOpen, setIsMenuOpen] = useState(false);
  const closeMenu = () => setIsMenuOpen(false);

  return (
    <Flex direction="column" minH="100vh" bg="neutral.50" className="public-site">
      <Box
        as="header"
        position="sticky"
        top={0}
        zIndex="docked"
        bg="rgba(255, 255, 255, 0.94)"
        backdropFilter="saturate(180%) blur(16px)"
        borderBottomWidth="1px"
        borderColor="rgba(0, 27, 61, 0.08)"
      >
        <Container maxW="1280px" px={{ base: 5, md: 8 }}>
          <Flex align="center" justify="space-between" h={{ base: '64px', md: '80px' }} gap={6}>
            <Flex as={RouterLink} to="/" align="center" aria-label="LGA Viagens — início">
              <Image
                src="/branding/lga-logo-horizontal-blue.png"
                alt="LGA Viagens"
                h={{ base: 8, md: 9 }}
                w="auto"
              />
            </Flex>

            <DesktopNav />

            <HStack spacing={2}>
              <Button
                as="a"
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                size="sm"
                leftIcon={<Icon as={MessageCircle} boxSize={4} />}
                borderRadius="full"
                bg="brand.800"
                color="white"
                _hover={{ bg: 'brand.700', transform: 'translateY(-1px)' }}
                _active={{ transform: 'translateY(0)' }}
                display={{ base: 'none', md: 'inline-flex' }}
              >
                Planejar viagem
              </Button>

              <IconButton
                aria-label={isMenuOpen ? 'Fechar menu' : 'Abrir menu'}
                aria-expanded={isMenuOpen}
                aria-controls="public-mobile-menu"
                icon={<Icon as={isMenuOpen ? X : MenuIcon} boxSize={5} />}
                variant="ghost"
                color="neutral.800"
                minW="44px"
                minH="44px"
                display={{ base: 'inline-flex', lg: 'none' }}
                onClick={() => setIsMenuOpen((open) => !open)}
              />
            </HStack>
          </Flex>

          {isMenuOpen && (
            <Box id="public-mobile-menu" display={{ base: 'block', lg: 'none' }} pb={6}>
              <Divider mb={4} borderColor="neutral.200" />
              <MobileNav onNavigate={closeMenu} />
            </Box>
          )}
        </Container>
      </Box>

      <Box as="main" id="main-content" flex="1">
        <Outlet />
      </Box>

      <Box as="footer" bg="brand.950" color="white">
        <Container maxW="1280px" px={{ base: 5, md: 8 }} py={{ base: 12, md: 16 }}>
          <Grid
            templateColumns={{ base: '1fr', md: '1.5fr 1fr 1fr 1.2fr' }}
            gap={{ base: 10, md: 8 }}
          >
            <VStack align="flex-start" spacing={5} maxW="sm">
              <Image
                src="/branding/lga-logo-horizontal-white.png"
                alt="LGA Viagens"
                h={9}
                w="auto"
              />
              <Text fontSize="sm" lineHeight="tall" color="whiteAlpha.700">
                Viagens planejadas com cuidado, do primeiro roteiro ao retorno para casa.
              </Text>
              <Button
                as="a"
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                size="sm"
                variant="outline"
                color="white"
                borderColor="whiteAlpha.400"
                borderRadius="full"
                _hover={{ bg: 'whiteAlpha.100' }}
                leftIcon={<Icon as={MessageCircle} boxSize={4} />}
              >
                Falar com um consultor
              </Button>
            </VStack>

            <VStack align="flex-start" spacing={3}>
              <Text fontSize="xs" fontWeight="700" color="whiteAlpha.500" letterSpacing="0.16em">
                NAVEGAÇÃO
              </Text>
              {navigation.map((item) => (
                <Text
                  key={item.to}
                  as={RouterLink}
                  to={item.to}
                  fontSize="sm"
                  color="whiteAlpha.800"
                  _hover={{ color: 'white' }}
                >
                  {item.label}
                </Text>
              ))}
              <Text
                as={RouterLink}
                to="/admin"
                fontSize="sm"
                color="whiteAlpha.600"
                _hover={{ color: 'white' }}
              >
                Área da equipe
              </Text>
            </VStack>

            <VStack align="flex-start" spacing={3}>
              <Text fontSize="xs" fontWeight="700" color="whiteAlpha.500" letterSpacing="0.16em">
                ATENDIMENTO
              </Text>
              <Text
                as="a"
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                fontSize="sm"
                color="whiteAlpha.800"
                _hover={{ color: 'white' }}
              >
                WhatsApp
              </Text>
              <Text fontSize="sm" color="whiteAlpha.600">
                Atendimento humano
              </Text>
              <Text fontSize="sm" color="whiteAlpha.600">
                Roteiros sob medida
              </Text>
            </VStack>

            <VStack align="flex-start" spacing={3}>
              <Text fontSize="xs" fontWeight="700" color="whiteAlpha.500" letterSpacing="0.16em">
                LEGAL
              </Text>
              {legalLinks.map((link) => (
                <Text
                  key={link.href}
                  as="a"
                  href={link.href}
                  fontSize="sm"
                  color="whiteAlpha.700"
                  _hover={{ color: 'white' }}
                >
                  {link.label}
                </Text>
              ))}
            </VStack>
          </Grid>

          <Flex
            mt={12}
            pt={6}
            borderTopWidth="1px"
            borderColor="whiteAlpha.200"
            direction={{ base: 'column', md: 'row' }}
            justify="space-between"
            gap={3}
            fontSize="xs"
            color="whiteAlpha.500"
          >
            <Text>© {currentYear} LGA Viagens. Todos os direitos reservados.</Text>
            <Text>Viagens com acompanhamento de verdade.</Text>
          </Flex>
        </Container>
      </Box>
    </Flex>
  );
}
