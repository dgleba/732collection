
import { QueryClient } from '@tanstack/vue-query';
// CHANGE THIS LINE: Add "-core" to the end of the package name
import { persistQueryClient } from '@tanstack/query-persist-client-core';
import { get, set, del } from 'idb-keyval';

export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      gcTime: 1000 * 60 * 60 * 24 * 7, // Keep cached data for 7 days
      staleTime: 1000 * 60 * 5,        // Consider data stale after 5 minutes
      networkMode: 'offlineFirst',
    },
    mutations: {
      networkMode: 'offlineFirst',
    },
  },
});

const indexedDBPersister = {
  persistClient: async (client) => {
    await set('vue-query-cache', client);
  },
  restoreClient: async () => {
    return await get('vue-query-cache');
  },
  removeClient: async () => {
    await del('vue-query-cache');
  },
};

persistQueryClient({
  queryClient,
  persister: indexedDBPersister,
  maxAge: 1000 * 60 * 60 * 24 * 7,
});
