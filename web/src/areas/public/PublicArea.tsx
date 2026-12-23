import { Route, Routes } from 'react-router-dom';
import PublicLayout from './layouts/PublicLayout';
import CatalogPage from './pages/CatalogPage';
import ContactPage from './pages/ContactPage';
import HomePage from './pages/HomePage';
import NotFoundPage from './pages/NotFoundPage';
import PackageDetailPage from './pages/PackageDetailPage';

export default function PublicArea() {
  return (
    <Routes>
      <Route element={<PublicLayout />}>
        <Route index element={<HomePage />} />
        <Route path="pacotes" element={<CatalogPage />} />
        <Route path="pacotes/:slug" element={<PackageDetailPage />} />
        <Route path="contato" element={<ContactPage />} />
        <Route path="*" element={<NotFoundPage />} />
      </Route>
    </Routes>
  );
}
