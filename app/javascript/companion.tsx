import React from 'react';
import { createRoot } from 'react-dom/client';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import CompanionPanel from './components/CompanionPanel';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      refetchOnWindowFocus: false,
      retry: 1,
    },
  },
});

function CompanionApp({ studentId }) {
  return (
    <QueryClientProvider client={queryClient}>
      <CompanionPanel studentId={studentId} />
    </QueryClientProvider>
  );
}

// Mount the app when DOM is ready
document.addEventListener('DOMContentLoaded', () => {
  const container = document.getElementById('companion-root');
  if (container) {
    const root = createRoot(container);
    root.render(React.createElement(CompanionApp, { studentId: container.dataset.studentId }));
  }
});

