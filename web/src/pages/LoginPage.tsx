import {
  Alert,
  AlertDescription,
  AlertIcon,
  Badge,
  Box,
  Button,
  Code,
  Flex,
  FormControl,
  FormLabel,
  Heading,
  HStack,
  Icon,
  IconButton,
  Image,
  Input,
  InputGroup,
  InputLeftElement,
  InputRightElement,
  Stack,
  Text,
  VStack,
} from '@chakra-ui/react';
import {
  CheckCircle2,
  ClipboardList,
  Eye,
  EyeOff,
  LockKeyhole,
  Mail,
  PackageCheck,
  QrCode,
} from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { Navigate, useNavigate, useSearchParams } from 'react-router-dom';
import { useAuthStore } from '../stores/authStore';

const currentYear = new Date().getFullYear();

const features = [
  {
    icon: PackageCheck,
    title: 'Roteiros e Pacotes',
    description: 'Monte pacotes completos com hospedagens, voos, passeios e traslados.',
  },
  {
    icon: QrCode,
    title: 'Vouchers Digitais',
    description: 'Emita vouchers com QR Code sincronizados em tempo real com o app mobile.',
  },
  {
    icon: ClipboardList,
    title: 'Controle Operacional',
    description: 'Acompanhe o status de cada reserva e os repasses a fornecedores.',
  },
];

export default function LoginPage() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const login = useAuthStore((state) => state.login);
  const status = useAuthStore((state) => state.status);
  const error = useAuthStore((state) => state.error);
  const clearError = useAuthStore((state) => state.clearError);
  const redirectParam = searchParams.get('redirect');
  const redirectTo =
    redirectParam?.startsWith('/') && !redirectParam.startsWith('//') ? redirectParam : '/';
  const isLoading = status === 'loading';

  if (status === 'authenticated') {
    return <Navigate to={redirectTo} replace />;
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    clearError();

    try {
      await login(email.trim(), password);
      navigate(redirectTo, { replace: true });
    } catch {
      // O erro é apresentado a partir do estado global de autenticação.
    }
  }

  return (
    <Flex minH="100vh" bg="neutral.50">
      <Flex
        display={{ base: 'none', lg: 'flex' }}
        w={{ lg: '46%', xl: '48%' }}
        minH="100vh"
        direction="column"
        justify="space-between"
        p={{ lg: 10, xl: 14 }}
        bg="brand.950"
        color="white"
        position="relative"
      >
        <Box position="relative" zIndex={1}>
          <Image
            src="/branding/lga-logo-horizontal-white.png"
            alt="LGA Viagens"
            h={{ lg: 10, xl: 12 }}
            w="auto"
          />
        </Box>

        <Stack spacing={7} maxW="xl" position="relative" zIndex={1}>
          <Badge
            alignSelf="flex-start"
            bg="whiteAlpha.200"
            color="white"
            px={3}
            py={1}
            borderRadius="full"
            fontSize="xs"
          >
            PORTAL DA EQUIPE
          </Badge>

          <Heading size="2xl" color="white" lineHeight="1.1" maxW="lg">
            Gestão completa de pacotes, reservas e vouchers.
          </Heading>

          <Text color="whiteAlpha.800" fontSize="lg" maxW="lg">
            Centralize o atendimento, controle pagamentos e envie roteiros direto para o
            aplicativo do passageiro.
          </Text>

          <VStack align="stretch" spacing={4} maxW="md">
            {features.map((feature) => (
              <HStack key={feature.title} align="flex-start" spacing={3}>
                <Flex
                  align="center"
                  justify="center"
                  boxSize={9}
                  borderRadius="lg"
                  bg="whiteAlpha.200"
                  flexShrink={0}
                >
                  <Icon as={feature.icon} boxSize={4.5} />
                </Flex>
                <Box>
                  <Text fontWeight="semibold" color="white">
                    {feature.title}
                  </Text>
                  <Text fontSize="sm" color="whiteAlpha.700">
                    {feature.description}
                  </Text>
                </Box>
              </HStack>
            ))}
          </VStack>
        </Stack>

        <VStack align="center" spacing={1} mt={8} color="whiteAlpha.800" fontSize="xs">
          <a
            href="/legal/politica-de-privacidade.html"
            target="_blank"
            rel="noopener noreferrer"
            style={{
              color: 'whiteAlpha.900',
              textDecoration: 'underline',
              textUnderlineOffset: '2px',
            }}
          >
            Política de Privacidade
          </a>
          <Text color="whiteAlpha.600">·</Text>
          <a
            href="/legal/termos-de-uso.html"
            target="_blank"
            rel="noopener noreferrer"
            style={{
              color: 'whiteAlpha.900',
              textDecoration: 'underline',
              textUnderlineOffset: '2px',
            }}
          >
            Termos de Uso
          </a>
          <Text color="whiteAlpha.600">·</Text>
          <a
            href="/legal/politica-de-cookies.html"
            target="_blank"
            rel="noopener noreferrer"
            style={{
              color: 'whiteAlpha.900',
              textDecoration: 'underline',
              textUnderlineOffset: '2px',
            }}
          >
            Cookies
          </a>
          <Text color="whiteAlpha.600">·</Text>
          <a
            href="/legal/reembolso.html"
            target="_blank"
            rel="noopener noreferrer"
            style={{
              color: 'whiteAlpha.900',
              textDecoration: 'underline',
              textUnderlineOffset: '2px',
            }}
          >
            Cancelamento e Reembolso
          </a>
          <Text color="whiteAlpha.600">·</Text>
          <a
            href="/legal/acessibilidade.html"
            target="_blank"
            rel="noopener noreferrer"
            style={{
              color: 'whiteAlpha.900',
              textDecoration: 'underline',
              textUnderlineOffset: '2px',
            }}
          >
            Acessibilidade
          </a>
        </VStack>

        <Text position="relative" zIndex={1} fontSize="sm" color="whiteAlpha.700">
          LGA Viagens © {currentYear}
        </Text>
      </Flex>

      <Flex
        flex="1"
        minH="100vh"
        align="center"
        justify="center"
        p={{ base: 5, md: 10 }}
        bg="neutral.50"
      >
        <Box id="main-content" w="full" maxW="md">
          <Image
            display={{ base: 'block', lg: 'none' }}
            src="/branding/lga-logo-horizontal-blue.png"
            alt="LGA Viagens"
            h={9}
            w="auto"
            mx="auto"
            mb={8}
          />

          <Box
            bg="white"
            borderWidth="1px"
            borderColor="neutral.200"
            borderRadius="2xl"
            boxShadow="xl"
            overflow="hidden"
          >
            <Box h="5px" bgGradient="linear(to-r, brand.800, brand.500, brand.300)" />
            <Box p={{ base: 6, md: 8 }}>
              <Stack spacing={1} mb={6}>
                <Heading size="lg">Acesse o painel</Heading>
                <Text color="neutral.500">
                  Use suas credenciais de staff para continuar.
                </Text>
              </Stack>

              <VStack align="center" spacing={1} mb={5} color="neutral.600" fontSize="xs">
                <a
                  href="/legal/politica-de-privacidade.html"
                  target="_blank"
                  rel="noopener noreferrer"
                  style={{
                    color: 'inherit',
                    textDecoration: 'underline',
                    textUnderlineOffset: '2px',
                  }}
                >
                  Política de Privacidade
                </a>
                <Text color="neutral.300">·</Text>
                <a
                  href="/legal/termos-de-uso.html"
                  target="_blank"
                  rel="noopener noreferrer"
                  style={{
                    color: 'inherit',
                    textDecoration: 'underline',
                    textUnderlineOffset: '2px',
                  }}
                >
                  Termos de Uso
                </a>
                <Text color="neutral.300">·</Text>
                <a
                  href="/legal/politica-de-cookies.html"
                  target="_blank"
                  rel="noopener noreferrer"
                  style={{
                    color: 'inherit',
                    textDecoration: 'underline',
                    textUnderlineOffset: '2px',
                  }}
                >
                  Cookies
                </a>
                <Text color="neutral.300">·</Text>
                <a
                  href="/legal/reembolso.html"
                  target="_blank"
                  rel="noopener noreferrer"
                  style={{
                    color: 'inherit',
                    textDecoration: 'underline',
                    textUnderlineOffset: '2px',
                  }}
                >
                  Cancelamento e Reembolso
                </a>
                <Text color="neutral.300">·</Text>
                <a
                  href="/legal/acessibilidade.html"
                  target="_blank"
                  rel="noopener noreferrer"
                  style={{
                    color: 'inherit',
                    textDecoration: 'underline',
                    textUnderlineOffset: '2px',
                  }}
                >
                  Acessibilidade
                </a>
              </VStack>

              {error && (
                <Alert status="error" borderRadius="lg" mb={5}>
                  <AlertIcon />
                  <AlertDescription>{error}</AlertDescription>
                </Alert>
              )}

              <form onSubmit={handleSubmit}>
                <Stack spacing={4}>
                  <FormControl isRequired>
                    <FormLabel>E-mail</FormLabel>
                    <InputGroup>
                      <InputLeftElement pointerEvents="none">
                        <Icon as={Mail} color="brand.500" />
                      </InputLeftElement>
                      <Input
                        type="email"
                        size="lg"
                        placeholder="voce@lga-viagens.com"
                        value={email}
                        onChange={(event) => setEmail(event.target.value)}
                        autoComplete="email"
                      />
                    </InputGroup>
                  </FormControl>

                  <FormControl isRequired>
                    <FormLabel>Senha</FormLabel>
                    <InputGroup>
                      <InputLeftElement pointerEvents="none">
                        <Icon as={LockKeyhole} color="brand.500" />
                      </InputLeftElement>
                      <Input
                        type={showPassword ? 'text' : 'password'}
                        size="lg"
                        placeholder="Sua senha"
                        value={password}
                        onChange={(event) => setPassword(event.target.value)}
                        autoComplete="current-password"
                        pr="3.25rem"
                      />
                      <InputRightElement width="3.25rem">
                        <IconButton
                          aria-label={showPassword ? 'Ocultar senha' : 'Mostrar senha'}
                          h="2rem"
                          size="sm"
                          variant="ghost"
                          color="neutral.500"
                          icon={showPassword ? <EyeOff size={17} /> : <Eye size={17} />}
                          onClick={() => setShowPassword((value) => !value)}
                        />
                      </InputRightElement>
                    </InputGroup>
                  </FormControl>

                  <Button
                    type="submit"
                    size="lg"
                    w="full"
                    mt={2}
                    isLoading={isLoading}
                    loadingText="Entrando..."
                  >
                    Entrar no painel
                  </Button>
                </Stack>
              </form>

              <HStack mt={6} spacing={2} color="neutral.600" justify="center">
                <Icon as={CheckCircle2} boxSize={4} />
                <Text fontSize="xs">Acesso restrito à equipe LGA Viagens.</Text>
              </HStack>

              {import.meta.env.DEV && (
                <Box mt={6} pt={4} borderTopWidth="1px" borderColor="neutral.200">
                  <Text fontSize="xs" fontWeight="semibold" color="brand.800" mb={1}>
                    Credenciais de desenvolvimento
                  </Text>
                  <Code
                    fontSize="xs"
                    display="block"
                    whiteSpace="normal"
                    bg="transparent"
                    color="brand.700"
                  >
                    owner@lga-viagens.local / Owner@123456
                  </Code>
                </Box>
              )}
            </Box>
          </Box>
        </Box>
      </Flex>
    </Flex>
  );
}
