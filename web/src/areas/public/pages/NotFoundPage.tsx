import { Box, Button, Container, Flex, Heading, HStack, Icon, Text } from '@chakra-ui/react';
import { ArrowLeft, Compass } from 'lucide-react';
import { Link as RouterLink } from 'react-router-dom';
import { useDocumentMeta } from '../../../shared/hooks/useDocumentMeta';

export default function NotFoundPage() {
  useDocumentMeta('Página não encontrada | LGA Viagens');

  return (
    <Box minH="60vh" bg="white" py={{ base: 16, md: 24 }}>
      <Container maxW="4xl" textAlign="center">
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
        <Text mt={6} fontSize="sm" fontWeight="700" color="sand.700">
          404
        </Text>
        <Heading as="h1" size="xl" mt={2}>
          Essa rota não está no roteiro.
        </Heading>
        <Text mt={3} color="neutral.600">
          O endereço que você tentou abrir não existe ou foi movido.
        </Text>
        <HStack justify="center" mt={8} spacing={3} flexWrap="wrap">
          <Button
            as={RouterLink}
            to="/"
            borderRadius="full"
            leftIcon={<Icon as={ArrowLeft} boxSize={4} />}
          >
            Voltar ao início
          </Button>
          <Button as={RouterLink} to="/pacotes" variant="outline" borderRadius="full">
            Ver pacotes
          </Button>
        </HStack>
      </Container>
    </Box>
  );
}
