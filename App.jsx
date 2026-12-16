import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';

// Public Pages
import Home from './pages/public/Home';
import About from './pages/public/About';
import HowItWorks from './pages/public/HowItWorks';
import Contact from './pages/public/Contact';
import Login from './pages/public/Login';
import Register from './pages/public/Register';

// Donor Pages
import DonorDashboard from './pages/donor/DonorDashboard';
import DonorProfile from './pages/donor/DonorProfile';
import DonorAvailability from './pages/donor/DonorAvailability';
import DonorNotifications from './pages/donor/DonorNotifications';
import DonorHistory from './pages/donor/DonorHistory';

// Hospital Pages
import HospitalDashboard from './pages/hospital/HospitalDashboard';
import HospitalRequests from './pages/hospital/HospitalRequests';
import CreateRequest from './pages/hospital/CreateRequest';
import DonorSearch from './pages/hospital/DonorSearch';
import RequestTracking from './pages/hospital/RequestTracking';

// Blood Bank Pages
import BloodBankDashboard from './pages/bloodbank/BloodBankDashboard';
import InventoryManager from './pages/bloodbank/InventoryManager';
import ExpiryAlerts from './pages/bloodbank/ExpiryAlerts';
import StockAlerts from './pages/bloodbank/StockAlerts';
import DonationRecords from './pages/bloodbank/DonationRecords';

// Admin Pages
import AdminDashboard from './pages/admin/AdminDashboard';
import UsersManager from './pages/admin/UsersManager';
import DonorsManager from './pages/admin/DonorsManager';
import HospitalsManager from './pages/admin/HospitalsManager';
import BloodBanksManager from './pages/admin/BloodBanksManager';
import AdminRequests from './pages/admin/AdminRequests';
import InventoryOverview from './pages/admin/InventoryOverview';
import Reports from './pages/admin/Reports';
import Analytics from './pages/admin/Analytics';
import AuditLogs from './pages/admin/AuditLogs';

function ProtectedRoute({ children, allowedRoles }) {
  const { user } = useAuth();
  if (!user) {
    return <Navigate to="/login" replace />;
  }
  if (allowedRoles && !allowedRoles.includes(user.role)) {
    return <Navigate to="/" replace />;
  }
  return children;
}

export default function App() {
  return (
    <AuthProvider>
      <Router>
        <Routes>
          {/* Public Routes */}
          <Route path="/" element={<Home />} />
          <Route path="/about" element={<About />} />
          <Route path="/how-it-works" element={<HowItWorks />} />
          <Route path="/contact" element={<Contact />} />
          <Route path="/login" element={<Login />} />
          <Route path="/register" element={<Register />} />

          {/* Donor Routes */}
          <Route path="/donor/dashboard" element={<ProtectedRoute allowedRoles={['DONOR', 'ADMIN']}><DonorDashboard /></ProtectedRoute>} />
          <Route path="/donor/profile" element={<ProtectedRoute allowedRoles={['DONOR', 'ADMIN']}><DonorProfile /></ProtectedRoute>} />
          <Route path="/donor/availability" element={<ProtectedRoute allowedRoles={['DONOR', 'ADMIN']}><DonorAvailability /></ProtectedRoute>} />
          <Route path="/donor/notifications" element={<ProtectedRoute allowedRoles={['DONOR', 'ADMIN']}><DonorNotifications /></ProtectedRoute>} />
          <Route path="/donor/history" element={<ProtectedRoute allowedRoles={['DONOR', 'ADMIN']}><DonorHistory /></ProtectedRoute>} />

          {/* Hospital Routes */}
          <Route path="/hospital/dashboard" element={<ProtectedRoute allowedRoles={['HOSPITAL', 'ADMIN']}><HospitalDashboard /></ProtectedRoute>} />
          <Route path="/hospital/requests" element={<ProtectedRoute allowedRoles={['HOSPITAL', 'ADMIN']}><HospitalRequests /></ProtectedRoute>} />
          <Route path="/hospital/requests/create" element={<ProtectedRoute allowedRoles={['HOSPITAL', 'ADMIN']}><CreateRequest /></ProtectedRoute>} />
          <Route path="/hospital/donor-search" element={<ProtectedRoute allowedRoles={['HOSPITAL', 'ADMIN']}><DonorSearch /></ProtectedRoute>} />
          <Route path="/hospital/request-tracking" element={<ProtectedRoute allowedRoles={['HOSPITAL', 'ADMIN']}><RequestTracking /></ProtectedRoute>} />

          {/* Blood Bank Routes */}
          <Route path="/bloodbank/dashboard" element={<ProtectedRoute allowedRoles={['BLOOD_BANK', 'ADMIN']}><BloodBankDashboard /></ProtectedRoute>} />
          <Route path="/bloodbank/inventory" element={<ProtectedRoute allowedRoles={['BLOOD_BANK', 'ADMIN']}><InventoryManager /></ProtectedRoute>} />
          <Route path="/bloodbank/expiry" element={<ProtectedRoute allowedRoles={['BLOOD_BANK', 'ADMIN']}><ExpiryAlerts /></ProtectedRoute>} />
          <Route path="/bloodbank/stock-alerts" element={<ProtectedRoute allowedRoles={['BLOOD_BANK', 'ADMIN']}><StockAlerts /></ProtectedRoute>} />
          <Route path="/bloodbank/donations" element={<ProtectedRoute allowedRoles={['BLOOD_BANK', 'ADMIN']}><DonationRecords /></ProtectedRoute>} />

          {/* Admin Routes */}
          <Route path="/admin/dashboard" element={<ProtectedRoute allowedRoles={['ADMIN']}><AdminDashboard /></ProtectedRoute>} />
          <Route path="/admin/users" element={<ProtectedRoute allowedRoles={['ADMIN']}><UsersManager /></ProtectedRoute>} />
          <Route path="/admin/donors" element={<ProtectedRoute allowedRoles={['ADMIN']}><DonorsManager /></ProtectedRoute>} />
          <Route path="/admin/hospitals" element={<ProtectedRoute allowedRoles={['ADMIN']}><HospitalsManager /></ProtectedRoute>} />
          <Route path="/admin/blood-banks" element={<ProtectedRoute allowedRoles={['ADMIN']}><BloodBanksManager /></ProtectedRoute>} />
          <Route path="/admin/requests" element={<ProtectedRoute allowedRoles={['ADMIN']}><AdminRequests /></ProtectedRoute>} />
          <Route path="/admin/inventory" element={<ProtectedRoute allowedRoles={['ADMIN']}><InventoryOverview /></ProtectedRoute>} />
          <Route path="/admin/reports" element={<ProtectedRoute allowedRoles={['ADMIN']}><Reports /></ProtectedRoute>} />
          <Route path="/admin/analytics" element={<ProtectedRoute allowedRoles={['ADMIN']}><Analytics /></ProtectedRoute>} />
          <Route path="/admin/audit-logs" element={<ProtectedRoute allowedRoles={['ADMIN']}><AuditLogs /></ProtectedRoute>} />

          {/* Fallback */}
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </Router>
    </AuthProvider>
  );
}
