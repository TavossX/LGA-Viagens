import {
  Alert,
  AlertDescription,
  AlertIcon,
  Badge,
  Box,
  Button,
  Flex,
  FormControl,
  FormHelperText,
  FormLabel,
  HStack,
  Icon,
  IconButton,
  Input,
  InputGroup,
  InputLeftElement,
  Skeleton,
  Table,
  TableContainer,
  Tbody,
  Td,
  Text,
  Th,
  Thead,
  Tr,
  useToast,
} from '@chakra-ui/react';
import { ArrowLeft, KeyRound, Search, Trash2, UserPlus, X } from 'lucide-react';
import { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { getAccessByPackage, grantAccess, revokeAccess } from '../api/clientAccess';
import { getCustomers } from '../api/customers';
import { getTravelPackageById } from '../api/packages';
import type {
  ClientAccessStatus,
  ClientTravelAccessDto,
  CustomerSummary,
} from '../api/types';
import PageHeader from '../components/PageHeader';
import { getApiErrorMessage } from '../utils/apiError';
import { formatDate } from '../utils/format';

const statusConfig: Record<
  ClientAccessStatus,
  { label: string; colorScheme: string }
> = {
  Active: { label: 'Ativo', colorScheme: 'green' },
  Revoked: { label: 'Revogado', colorScheme: 'red' },
  Expired: { label: 'Expirado', colorScheme: 'orange' },
};

export default function PackageAccessPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const toast = useToast();

  const [packageTitle, setPackageTitle] = useState<string | null>(null);
  const [accesses, setAccesses] = useState<ClientTravelAccessDto[] | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);
  const [actionId, setActionId] = useState<string | null>(null);

  const [customerSearch, setCustomerSearch] = useState('');
  const [customerResults, setCustomerResults] = useState<CustomerSummary[]>([]);
  const [selectedCustomer, setSelectedCustomer] = useState<CustomerSummary | null>(null);
  const [expiresAt, setExpiresAt] = useState('');
  const [isGranting, setIsGranting] = useState(false);

  useEffect(() => {
    let active = true;

    getTravelPackageById(id)
      .then((pkg) => {
        if (active) {
          setPackageTitle(pkg.title);
        }
      })
      .catch(() => {
        if (active) {
          setPackageTitle(null);
        }
      });

    return () => {
      active = false;
    };
  }, [id]);

  useEffect(() => {
    const controller = new AbortController();
    setIsLoading(true);
    setError(null);

    getAccessByPackage(id, controller.signal)
      .then((result) => {
        if (!controller.signal.aborted) {
          setAccesses(result);
        }
      })
      .catch((requestError) => {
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
  }, [id, reloadKey]);

  useEffect(() => {
    const term = customerSearch.trim();

    if (term.length < 2) {
      setCustomerResults([]);
      return;
    }

    const controller = new AbortController();
    const timeout = window.setTimeout(() => {
      getCustomers({ search: term, page: 1, pageSize: 6 }, controller.signal)
        .then((result) => {
          if (!controller.signal.aborted) {
            setCustomerResults(result.items);
          }
        })
        .catch(() => {
          if (!controller.signal.aborted) {
            setCustomerResults([]);
          }
        });
    }, 300);

    return () => {
      window.clearTimeout(timeout);
      controller.abort();
    };
  }, [customerSearch]);

  function selectCustomer(customer: CustomerSummary) {
    setSelectedCustomer(customer);
    setCustomerSearch('');
    setCustomerResults([]);
  }

  async function handleGrant() {
    if (!selectedCustomer) {
      toast({
        title: 'Selecione um cliente',
        status: 'warning',
        duration: 3000,
        isClosable: true,
      });
      return;
    }

    setIsGranting(true);

    try {
      await grantAccess(id, {
        customerId: selectedCustomer.id,
        expiresAt: expiresAt ? new Date(expiresAt).toISOString() : undefined,
      });

      toast({
        title: 'Acesso concedido com sucesso',
        status: 'success',
        duration: 2500,
        isClosable: true,
      });

      setSelectedCustomer(null);
      setExpiresAt('');
      setReloadKey((key) => key + 1);
    } catch (requestError) {
      toast({
        title: 'Não foi possível conceder o acesso',
        description: getApiErrorMessage(requestError),
        status: 'error',
        duration: 5000,
        isClosable: true,
      });
    } finally {
      setIsGranting(false);
    }
  }

  async function handleRevoke(access: ClientTravelAccessDto) {
    const confirmed = window.confirm(
      `Revogar o acesso de "${access.customerName}" a esta viagem?`,
    );

    if (!confirmed) {
      return;
    }

    setActionId(access.id);

    try {
      await revokeAccess(id, access.id);
      toast({
        title: 'Acesso revogado',
        status: 'success',
        duration: 2500,
        isClosable: true,
      });
      setReloadKey((key) => key + 1);
    } catch (requestError) {
      toast({
        title: 'Não foi possível revogar o acesso',
        description: getApiErrorMessage(requestError),
        status: 'error',
        duration: 5000,
        isClosable: true,
      });
    } finally {
      setActionId(null);
    }
  }

  return (
    <Box>
      <PageHeader
        title="Acesso do Cliente"
        description={
          packageTitle
            ? `Libere ou revogue o acesso à viagem "${packageTitle}".`
            : 'Libere ou revogue o acesso dos clientes a esta viagem.'
        }
        action={
          <Button
            variant="outline"
            leftIcon={<ArrowLeft size={16} />}
            onClick={() => navigate('/admin/packages')}
          >
            Voltar para pacotes
          </Button>
        }
      />

      <Box
        bg="white"
        borderWidth="1px"
        borderColor="neutral.200"
        borderRadius="xl"
        shadow="sm"
        p={6}
        mb={6}
      >
        <HStack spacing={2} mb={4}>
          <Icon as={KeyRound} color="brand.500" />
          <Text fontWeight="semibold" color="neutral.800">
            Conceder acesso
          </Text>
        </HStack>

        <Flex gap={4} wrap="wrap" align="flex-end">
          <FormControl maxW={{ base: 'full', md: '360px' }} flex={{ base: '1 1 100%', md: '0 1 360px' }}>
            <FormLabel fontSize="sm">Cliente</FormLabel>
            {selectedCustomer ? (
              <Flex
                align="center"
                justify="space-between"
                borderWidth="1px"
                borderColor="brand.300"
                bg="brand.50"
                borderRadius="md"
                px={3}
                h="40px"
              >
                <Box minW={0}>
                  <Text fontSize="sm" fontWeight="medium" noOfLines={1}>
                    {selectedCustomer.fullName}
                  </Text>
                  {selectedCustomer.email && (
                    <Text fontSize="xs" color="neutral.500" noOfLines={1}>
                      {selectedCustomer.email}
                    </Text>
                  )}
                </Box>
                <IconButton
                  aria-label="Remover cliente selecionado"
                  icon={<X size={14} />}
                  size="xs"
                  variant="ghost"
                  onClick={() => setSelectedCustomer(null)}
                />
              </Flex>
            ) : (
              <Box position="relative">
                <InputGroup>
                  <InputLeftElement pointerEvents="none">
                    <Icon as={Search} color="neutral.400" />
                  </InputLeftElement>
                  <Input
                    placeholder="Buscar por nome ou e-mail"
                    value={customerSearch}
                    onChange={(event) => setCustomerSearch(event.target.value)}
                    autoComplete="off"
                  />
                </InputGroup>
                {customerResults.length > 0 && (
                  <Box
                    position="absolute"
                    top="calc(100% + 4px)"
                    left={0}
                    right={0}
                    zIndex={20}
                    maxH="240px"
                    overflowY="auto"
                    bg="white"
                    borderWidth="1px"
                    borderColor="neutral.200"
                    borderRadius="lg"
                    boxShadow="md"
                    py={1}
                  >
                    {customerResults.map((customer) => (
                      <Box
                        key={customer.id}
                        px={3}
                        py={2}
                        cursor="pointer"
                        _hover={{ bg: 'brand.50' }}
                        onMouseDown={(event) => {
                          event.preventDefault();
                          selectCustomer(customer);
                        }}
                      >
                        <Text fontSize="sm" fontWeight="medium" noOfLines={1}>
                          {customer.fullName}
                        </Text>
                        {customer.email && (
                          <Text fontSize="xs" color="neutral.500" noOfLines={1}>
                            {customer.email}
                          </Text>
                        )}
                      </Box>
                    ))}
                  </Box>
                )}
              </Box>
            )}
            <FormHelperText fontSize="xs">
              Digite ao menos 2 caracteres para buscar.
            </FormHelperText>
          </FormControl>

          <FormControl maxW={{ base: 'full', md: '240px' }} flex={{ base: '1 1 100%', md: '0 1 240px' }}>
            <FormLabel fontSize="sm">Expira em (opcional)</FormLabel>
            <Input
              type="datetime-local"
              value={expiresAt}
              onChange={(event) => setExpiresAt(event.target.value)}
            />
          </FormControl>

          <Button
            colorScheme="brand"
            leftIcon={<UserPlus size={16} />}
            onClick={handleGrant}
            isLoading={isGranting}
            isDisabled={!selectedCustomer}
          >
            Conceder acesso
          </Button>
        </Flex>
      </Box>

      <Box
        bg="white"
        borderWidth="1px"
        borderColor="neutral.200"
        borderRadius="xl"
        shadow="sm"
        overflow="hidden"
      >
        {error && (
          <Alert status="error" m={4} borderRadius="lg">
            <AlertIcon />
            <AlertDescription flex="1">{error}</AlertDescription>
            <Button size="sm" ml={3} onClick={() => setReloadKey((key) => key + 1)}>
              Tentar novamente
            </Button>
          </Alert>
        )}

        <TableContainer>
          <Table variant="simple" size="md">
            <Thead bg="neutral.50">
              <Tr>
                <Th>Cliente</Th>
                <Th>Status</Th>
                <Th>Concedido em</Th>
                <Th>Expira em</Th>
                <Th isNumeric>Ações</Th>
              </Tr>
            </Thead>
            <Tbody>
              {isLoading ? (
                Array.from({ length: 3 }).map((_, rowIndex) => (
                  <Tr key={rowIndex}>
                    {Array.from({ length: 5 }).map((__, cellIndex) => (
                      <Td key={cellIndex}>
                        <Skeleton height="20px" />
                      </Td>
                    ))}
                  </Tr>
                ))
              ) : accesses && accesses.length > 0 ? (
                accesses.map((access) => {
                  const config = statusConfig[access.status];

                  return (
                    <Tr key={access.id} _hover={{ bg: 'brand.50' }}>
                      <Td>
                        <Text fontWeight="semibold">{access.customerName}</Text>
                        {access.customerEmail && (
                          <Text fontSize="xs" color="neutral.500">
                            {access.customerEmail}
                          </Text>
                        )}
                      </Td>
                      <Td>
                        <Badge
                          colorScheme={config.colorScheme}
                          variant="subtle"
                          borderRadius="full"
                          px={2.5}
                          py={0.5}
                        >
                          {config.label}
                        </Badge>
                      </Td>
                      <Td fontSize="sm">{formatDate(access.grantedAt)}</Td>
                      <Td fontSize="sm">
                        {access.expiresAt ? formatDate(access.expiresAt) : 'Sem expiração'}
                      </Td>
                      <Td isNumeric>
                        <IconButton
                          aria-label="Revogar acesso"
                          icon={<Trash2 size={16} />}
                          size="xs"
                          variant="ghost"
                          colorScheme="red"
                          isLoading={actionId === access.id}
                          isDisabled={access.status === 'Revoked'}
                          onClick={() => handleRevoke(access)}
                        />
                      </Td>
                    </Tr>
                  );
                })
              ) : (
                <Tr>
                  <Td colSpan={5} py={10} textAlign="center">
                    <Text color="neutral.500">
                      Nenhum cliente com acesso a esta viagem ainda.
                    </Text>
                  </Td>
                </Tr>
              )}
            </Tbody>
          </Table>
        </TableContainer>
      </Box>
    </Box>
  );
}
