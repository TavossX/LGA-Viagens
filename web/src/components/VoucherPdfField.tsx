import {
  Button,
  FormControl,
  FormErrorMessage,
  FormHelperText,
  FormLabel,
  HStack,
  Input,
  Text,
} from '@chakra-ui/react';
import { Upload } from 'lucide-react';
import { useRef, useState } from 'react';
import { uploadVoucher } from '../api/uploads';
import { getApiErrorMessage } from '../utils/apiError';

const MAX_FILE_SIZE = 10 * 1024 * 1024;

interface VoucherPdfFieldProps {
  storageKey?: string;
  fileName?: string;
  onChange: (storageKey: string, fileName: string) => void;
}

export default function VoucherPdfField({
  storageKey,
  fileName,
  onChange,
}: VoucherPdfFieldProps) {
  const fileInputRef = useRef<HTMLInputElement>(null);
  const [isUploading, setIsUploading] = useState(false);
  const [uploadError, setUploadError] = useState<string | null>(null);

  async function handleFile(file: File | undefined) {
    if (!file) {
      return;
    }

    setUploadError(null);

    if (file.type !== 'application/pdf' && !file.name.toLowerCase().endsWith('.pdf')) {
      setUploadError('Envie o voucher em formato PDF.');
      return;
    }

    if (file.size > MAX_FILE_SIZE) {
      setUploadError('O PDF do voucher deve ter no máximo 10 MB.');
      return;
    }

    setIsUploading(true);

    try {
      const result = await uploadVoucher(file);
      onChange(result.storageKey, result.fileName);
    } catch (requestError) {
      setUploadError(getApiErrorMessage(requestError));
    } finally {
      setIsUploading(false);

      if (fileInputRef.current) {
        fileInputRef.current.value = '';
      }
    }
  }

  return (
    <FormControl isInvalid={Boolean(uploadError)}>
      <FormLabel>Voucher (PDF)</FormLabel>

      <Input
        ref={fileInputRef}
        type="file"
        accept="application/pdf,.pdf"
        display="none"
        onChange={(event) => void handleFile(event.target.files?.[0])}
      />

      {storageKey ? (
        <HStack spacing={2} flexWrap="wrap">
          <Text fontSize="sm" fontWeight="medium" color="neutral.700">
            {fileName || 'voucher.pdf'}
          </Text>
          <Button
            size="xs"
            variant="outline"
            onClick={() => fileInputRef.current?.click()}
            isLoading={isUploading}
          >
            Trocar
          </Button>
          <Button
            size="xs"
            variant="ghost"
            colorScheme="red"
            onClick={() => {
              setUploadError(null);
              onChange('', '');
            }}
          >
            Remover
          </Button>
        </HStack>
      ) : (
        <Button
          size="sm"
          variant="outline"
          colorScheme="brand"
          alignSelf="start"
          leftIcon={<Upload size={14} />}
          onClick={() => fileInputRef.current?.click()}
          isLoading={isUploading}
        >
          Enviar PDF do voucher
        </Button>
      )}

      <FormHelperText>
        PDF de até 10 MB, disponível para leitura offline pelo cliente.
      </FormHelperText>
      <FormErrorMessage>{uploadError}</FormErrorMessage>
    </FormControl>
  );
}
