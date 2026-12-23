import { Navigate, Route, Routes } from 'react-router-dom';
import AdminLayout from '../../components/AdminLayout';
import ProtectedRoute from '../../components/ProtectedRoute';
import CustomersPage from '../../pages/CustomersPage';
import DashboardPage from '../../pages/DashboardPage';
import LoginPage from '../../pages/LoginPage';
import PackageAccessPage from '../../pages/PackageAccessPage';
import PackageFormPage from '../../pages/PackageFormPage';
import PackagesPage from '../../pages/PackagesPage';
import TourTemplatesPage from '../../pages/TourTemplatesPage';

export default function AdminArea() {
  return (
    <Routes>
      <Route path="login" element={<LoginPage />} />
      <Route element={<ProtectedRoute />}>
        <Route element={<AdminLayout />}>
          <Route index element={<DashboardPage />} />
          <Route path="customers" element={<CustomersPage />} />
          <Route path="packages" element={<PackagesPage />} />
          <Route path="packages/new" element={<PackageFormPage />} />
          <Route path="packages/:id/edit" element={<PackageFormPage />} />
          <Route path="packages/:id/access" element={<PackageAccessPage />} />
          <Route path="tour-templates" element={<TourTemplatesPage />} />
        </Route>
      </Route>
      <Route path="*" element={<Navigate to="/admin" replace />} />
    </Routes>
  );
}
