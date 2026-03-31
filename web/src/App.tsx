import { Routes, Route } from 'react-router-dom'

// Placeholder pages — replace with real components as you build
function HomePage() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50">
      <div className="text-center">
        <h1 className="text-4xl font-bold text-primary-600 mb-4">مرحبا</h1>
        <p className="text-xl text-gray-600">Merhaba — Community Services Marketplace</p>
        <p className="mt-4 text-sm text-gray-400">Development environment is running ✓</p>
      </div>
    </div>
  )
}

function NotFoundPage() {
  return (
    <div className="min-h-screen flex items-center justify-center">
      <h1 className="text-2xl font-semibold text-gray-700">404 — Page not found</h1>
    </div>
  )
}

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<HomePage />} />
      <Route path="*" element={<NotFoundPage />} />
    </Routes>
  )
}
