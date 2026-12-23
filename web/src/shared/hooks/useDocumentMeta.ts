import { useEffect } from 'react';

const DEFAULT_DESCRIPTION =
  'Pacotes de viagem, roteiros personalizados e experiências selecionadas pela LGA Viagens.';

export function useDocumentMeta(title: string, description = DEFAULT_DESCRIPTION) {
  useEffect(() => {
    document.title = title;

    let meta = document.querySelector<HTMLMetaElement>('meta[name="description"]');

    if (!meta) {
      meta = document.createElement('meta');
      meta.name = 'description';
      document.head.appendChild(meta);
    }

    meta.content = description;
  }, [title, description]);
}
