import { Center, Spinner } from '@chakra-ui/react';
import { lazy, Suspense } from 'react';
import { Navigate, Route, Routes, useLocation } from 'react-router-dom';

const PublicArea = lazy(() => import('./areas/public/PublicArea'));
const AdminArea = lazy(() => import('./areas/admin/AdminArea'));

function LegacyLoginRedirect() {
  const location = useLocation();
  return <Navigate to={`/admin/login${location.search}`} replace />;
}

function LegacyAdminRedirect() {
  const location = useLocation();
  return <Navigate to={`/admin${location.pathname}${location.search}`} replace />;
}

export default function App() {
  return (
    <Suspense
      fallback={
        <Center minH="60vh">
          <Spinner size="lg" color="brand.500" thickness="3px" />
        </Center>
      }
    >
      <Routes>
        <Route path="/admin/*" element={<AdminArea />} />
        <Route path="/login" element={<LegacyLoginRedirect />} />
        <Route path="/packages/*" element={<LegacyAdminRedirect />} />
        <Route path="/customers/*" element={<LegacyAdminRedirect />} />
        <Route path="/tour-templates/*" element={<LegacyAdminRedirect />} />
        <Route path="/*" element={<PublicArea />} />
      </Routes>
    </Suspense>
  );
}
