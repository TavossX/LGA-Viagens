import { Flex, Heading, Text, VStack } from '@chakra-ui/react';
import type { ReactNode } from 'react';

interface SectionIntroProps {
  eyebrow?: string;
  title: string;
  description?: string;
  align?: 'left' | 'center';
  tone?: 'light' | 'dark';
  action?: ReactNode;
  titleId?: string;
}

export default function SectionIntro({
  eyebrow,
  title,
  description,
  align = 'left',
  tone = 'light',
  action,
  titleId,
}: SectionIntroProps) {
  const isDark = tone === 'dark';
  const isCentered = align === 'center';

  return (
    <Flex
      direction={{ base: 'column', md: isCentered ? 'column' : 'row' }}
      align={{ base: isCentered ? 'center' : 'flex-start', md: isCentered ? 'center' : 'flex-end' }}
      justify="space-between"
      gap={{ base: 5, md: 8 }}
      mb={{ base: 10, md: 14 }}
      textAlign={isCentered ? 'center' : 'left'}
    >
      <VStack align={isCentered ? 'center' : 'flex-start'} spacing={4} maxW={isCentered ? '3xl' : '2xl'}>
        {eyebrow && (
          <Text
            fontSize="xs"
            fontWeight="700"
            letterSpacing="0.18em"
            textTransform="uppercase"
            color={isDark ? 'sand.300' : 'sand.700'}
          >
            {eyebrow}
          </Text>
        )}
        <Heading
          as="h2"
          id={titleId}
          fontSize={{ base: '3xl', md: '5xl' }}
          lineHeight="1.04"
          color={isDark ? 'white' : 'neutral.900'}
        >
          {title}
        </Heading>
        {description && (
          <Text
            fontSize={{ base: 'md', md: 'lg' }}
            lineHeight="tall"
            color={isDark ? 'whiteAlpha.700' : 'neutral.600'}
            maxW="2xl"
          >
            {description}
          </Text>
        )}
      </VStack>
      {action}
    </Flex>
  );
}
