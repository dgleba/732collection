#!/bin/bash

# Create necessary directories
mkdir -p src/components

# 1. Write package.json
cat << 'EOF' > package.json
{
  "name": "vue-offline-memos",
  "private": true,
  "version": "0.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "@codemirror/commands": "^6.0.0",
    "@codemirror/lang-markdown": "^6.0.0",
    "@codemirror/state": "^6.0.0",
    "@codemirror/view": "^6.0.0",
    "@tanstack/query-sync-storage-persister": "^5.0.0",
    "@tanstack/vue-query": "^5.0.0",
    "axios": "^1.6.0",
    "idb-keyval": "^6.2.1",
    "marked": "^11.0.0",
    "vue": "^3.4.0"
  },
  "devDependencies": {
    "@vitejs/plugin-vue": "^5.0.0",
    "vite": "^5.0.0",
    "vite-plugin-pwa": "^0.19.0"
  }
}
EOF

# 2. Write vite.config.js
cat << 'EOF' > vite.config.js
import { defineConfig } from 'vite';
import vue from '@vitejs/plugin-vue';
import { VitePWA } from 'vite-plugin-pwa';

export default defineConfig({
  plugins: [
    vue(),
    VitePWA({
      registerType: 'autoUpdate',
      workbox: {
        globPatterns: ['**/*.{js,css,html,ico,png,svg}'],
        runtimeCaching: [
          {
            urlPattern: /^http:\/\/localhost:8000\/api\/.*$/,
            handler: 'NetworkFirst',
            options: {
              cacheName: 'api-cache',
              expiration: { maxEntries: 50, maxAgeSeconds: 60 * 60 * 24 }
            }
          }
        ]
      },
      manifest: {
        name: 'Offline Memos App',
        short_name: 'MemosPWA',
        description: 'Offline-first sequential query sync memo pad',
        theme_color: '#1a73e8',
        icons: [
          { src: 'pwa-192x192.png', sizes: '192x192', type: 'image/png' },
          { src: 'pwa-512x512.png', sizes: '512x512', type: 'image/png' }
        ]
      }
    })
  ]
});
EOF

# 3. Write index.html
cat << 'EOF' > index.html
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <link rel="icon" type="image/svg+xml" href="/vite.svg" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Offline Memos PWA</title>
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.js"></script>
  </body>
</html>
EOF

# 4. Write src/main.js
cat << 'EOF' > src/main.js
import { createApp } from 'vue';
import App from './App.vue';
import { VueQueryPlugin } from '@tanstack/vue-query';
import { queryClient } from './queryClient';

const app = createApp(App);

app.use(VueQueryPlugin, { queryClient });
app.mount('#app');
EOF

# 5. Write src/queryClient.js
cat << 'EOF' > src/queryClient.js
import { QueryClient } from '@tanstack/vue-query';
import { persistQueryClient } from '@tanstack/query-persist-client';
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
EOF

# 6. Write src/api.js
cat << 'EOF' > src/api.js
import axios from 'axios';

const API_BASE = 'http://localhost:8000/api'; 

export const api = axios.create({
  baseURL: API_BASE,
  headers: {
    'Authorization': 'Api-Key YOUR_DRF_API_KEY',
    'Content-Type': 'application/json',
  },
});

export const MemoAPI = {
  getAll: async () => {
    const { data } = await api.get('/memos/');
    return data;
  },
  create: async (memo) => {
    const { data } = await api.post('/memos/', memo);
    return data;
  },
};

export const TagAPI = {
  getAll: async () => {
    const { data } = await api.get('/tags/');
    return data;
  },
};
EOF

# 7. Write src/components/NppEditor.vue
cat << 'EOF' > src/components/NppEditor.vue
<template>
  <div ref="editorContainer" class="npp-editor"></div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount, watch } from 'vue';
import { EditorState } from '@codemirror/state';
import { EditorView, keymap, lineNumbers } from '@codemirror/view';
import { markdown } from '@codemirror/lang-markdown';
import { defaultKeymap, history, historyKeymap, indentWithTab } from '@codemirror/commands';

const props = defineProps({
  modelValue: { type: String, default: '' }
});
const emit = defineEmits(['update:modelValue']);

const editorContainer = ref(null);
let view = null;

const nppKeybindings = [
  { key: 'Ctrl-d', run: (view) => { 
    const { state } = view;
    const line = state.doc.lineAt(state.selection.main.head);
    view.dispatch({
      changes: { from: line.end, insert: '\n' + line.text },
      selection: { anchor: state.selection.main.head + line.text.length + 1 }
    });
    return true;
  }},
  { key: 'Ctrl-l', run: (view) => {
    const { state } = view;
    const line = state.doc.lineAt(state.selection.main.head);
    view.dispatch({
      changes: { from: line.from, to: Math.min(line.to + 1, state.doc.length) }
    });
    return true;
  }},
  indentWithTab
];

onMounted(() => {
  const startState = EditorState.create({
    doc: props.modelValue,
    extensions: [
      lineNumbers(),
      history(),
      markdown(),
      keymap.of([...nppKeybindings, ...defaultKeymap, ...historyKeymap]),
      EditorView.updateListener.of((update) => {
        if (update.docChanged) {
          emit('update:modelValue', update.state.doc.toString());
        }
      }),
    ],
  });

  view = new EditorView({
    state: startState,
    parent: editorContainer.value,
  });
});

watch(() => props.modelValue, (newVal) => {
  if (view && newVal !== view.state.doc.toString()) {
    view.dispatch({
      changes: { from: 0, to: view.state.doc.length, insert: newVal }
    });
  }
});

onBeforeUnmount(() => {
  if (view) view.destroy();
});
</script>

<style scoped>
.npp-editor {
  border: 1px solid #ccc;
  border-radius: 4px;
  font-family: 'Courier New', Courier, monospace;
  min-height: 150px;
  background: #fff;
}
:deep(.cm-editor) {
  height: 200px;
}
</style>
EOF

# 8. Write src/App.vue
cat << 'EOF' > src/App.vue
<template>
  <div id="app" class="container">
    <header>
      <h1>Offline Memos Capable PWA</h1>
      <span :class="['badge', isOnline ? 'online' : 'offline']">
        {{ isOnline ? '● Online' : '● Offline Mode (Changes will sync later)' }}
      </span>
    </header>

    <section class="editor-section">
      <h3>New Memo</h3>
      <NppEditor v-model="newMemoBody" />
      <button @click="handleSaveMemo" :disabled="!newMemoBody.trim()" class="btn-save">
        Save Memo
      </button>
    </section>

    <section class="search-section">
      <div class="search-tokens">
        <span v-for="(term, idx) in searchTerms" :key="idx" class="token">
          {{ term }}
          <button @click="removeSearchTerm(idx)">&times;</button>
        </span>
        <input 
          v-model="searchInput" 
          @keydown.enter.prevent="addSearchTerm"
          @input="handleTagSuggestions"
          placeholder="Type search terms or tags and press Enter..." 
          type="text"
        />
      </div>

      <div v-if="suggestedTags.length" class="suggestions">
        <div 
          v-for="tag in suggestedTags" 
          :key="tag.id" 
          @click="addTagToSearch(tag.name)" 
          class="suggestion-item"
        >
          #{{ tag.name }}
        </div>
      </div>
    </section>

    <main class="memo-list">
      <div v-if="isLoading">Loading content safely...</div>
      
      <div v-for="memo in filteredMemos" :key="memo.id || memo._localId" class="memo-card">
        <div class="memo-meta">
          <small>Created: {{ new Date(memo.created_at).toLocaleString() }}</small>
          <span v-if="memo.isPending" class="sync-indicator">Syncing soon...</span>
        </div>

        <div class="memo-content">
          <div v-if="activeViewMemoId !== memo.id">
            <p class="truncated-text">{{ truncateText(memo.body, 120) }}</p>
            <button @click="activeViewMemoId = memo.id" class="btn-link">View Markdown</button>
          </div>
          <div v-else>
            <div class="markdown-body" v-html="renderMarkdownAndLinks(memo.body)"></div>
            <button @click="activeViewMemoId = null" class="btn-link">Close View</button>
          </div>
        </div>
      </div>
      
      <div v-if="filteredMemos.length === 0" class="empty-state">
        No memos match your current search constraints.
      </div>
    </main>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue';
import { useQuery, useMutation, useQueryClient } from '@tanstack/vue-query';
import { MemoAPI, TagAPI } from './api';
import NppEditor from './components/NppEditor.vue';
import { Marked } from 'marked';

const queryClient = useQueryClient();
const isOnline = ref(navigator.onLine);

const newMemoBody = ref('');
const searchInput = ref('');
const searchTerms = ref([]);
const suggestedTags = ref([]);
const activeViewMemoId = ref(null);

const marked = new Marked();

const updateOnlineStatus = () => { isOnline.value = navigator.onLine; };
onMounted(() => {
  window.addEventListener('online', updateOnlineStatus);
  window.addEventListener('offline', updateOnlineStatus);
});
onUnmounted(() => {
  window.removeEventListener('online', updateOnlineStatus);
  window.removeEventListener('offline', updateOnlineStatus);
});

const { data: memos = [], isLoading } = useQuery({
  queryKey: ['memos'],
  queryFn: MemoAPI.getAll,
});

const { data: tags = [] } = useQuery({
  queryKey: ['tags'],
  queryFn: TagAPI.getAll,
});

const { mutate: createMemo } = useMutation({
  mutationFn: MemoAPI.create,
  onMutate: async (newMemo) => {
    await queryClient.cancelQueries({ queryKey: ['memos'] });
    const previousMemos = queryClient.getQueryData(['memos']) || [];

    const optimisticMemo = {
      ...newMemo,
      id: null,
      _localId: Date.now(),
      created_at: new Date().toISOString(),
      isPending: true
    };

    queryClient.setQueryData(['memos'], [optimisticMemo, ...previousMemos]);
    return { previousMemos };
  },
  onError: (err, newMemo, context) => {
    queryClient.setQueryData(['memos'], context.previousMemos);
  },
  onSettled: () => {
    queryClient.invalidateQueries({ queryKey: ['memos'] });
  },
});

const addSearchTerm = () => {
  const term = searchInput.value.trim().toLowerCase();
  if (term && !searchTerms.value.includes(term)) {
    searchTerms.value.push(term);
    searchInput.value = '';
    suggestedTags.value = [];
  }
};

const removeSearchTerm = (index) => {
  searchTerms.value.splice(index, 1);
};

const handleTagSuggestions = () => {
  const query = searchInput.value.trim().toLowerCase();
  if (!query) {
    suggestedTags.value = [];
    return;
  }
  suggestedTags.value = tags.value.filter(t => t.name.toLowerCase().includes(query));
};

const addTagToSearch = (tagName) => {
  const formattedTag = `#${tagName}`.toLowerCase();
  if (!searchTerms.value.includes(formattedTag)) {
    searchTerms.value.push(formattedTag);
  }
  searchInput.value = '';
  suggestedTags.value = [];
};

const filteredMemos = computed(() => {
  if (searchTerms.value.length === 0) return memos.value;
  
  return memos.value.filter(memo => {
    const textContent = (memo.body || '').toLowerCase();
    return searchTerms.value.every(term => textContent.includes(term));
  });
});

const handleSaveMemo = () => {
  createMemo({ body: newMemoBody.value });
  newMemoBody.value = '';
};

const truncateText = (text, maxLen) => {
  if (!text) return '';
  return text.length > maxLen ? text.substring(0, maxLen) + '...' : text;
};

const renderMarkdownAndLinks = (rawText) => {
  if (!rawText) return '';
  const urlRegex = /(https?:\/\/[^\s]+)/g;
  const withLiveLinks = rawText.replace(urlRegex, (url) => `<a href="${url}" target="_blank" rel="noopener">${url}</a>`);
  return marked.parse(withLiveLinks);
};
</script>

<style scoped>
.container { max-width: 700px; margin: 0 auto; padding: 20px; font-family: system-ui, sans-serif; }
header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #eee; padding-bottom: 10px; }
.badge { padding: 4px 8px; border-radius: 12px; font-size: 0.8rem; font-weight: bold; }
.online { background-color: #e6f4ea; color: #137333; }
.offline { background-color: #fce8e6; color: #c5221f; }
.editor-section, .search-section { margin: 20px 0; position: relative; }
.btn-save { margin-top: 8px; padding: 8px 16px; background: #1a73e8; color: white; border: none; border-radius: 4px; cursor: pointer; }
.search-tokens { border: 1px solid #ccc; border-radius: 4px; padding: 6px; display: flex; flex-wrap: wrap; gap: 6px; align-items: center; }
.token { background: #e8eaed; padding: 2px 8px; border-radius: 4px; display: flex; align-items: center; gap: 4px; font-size: 0.9rem; }
.token button { background: none; border: none; cursor: pointer; font-weight: bold; }
.search-tokens input { border: none; outline: none; flex-grow: 1; min-width: 150px; font-size: 1rem; }
.suggestions { position: absolute; background: white; border: 1px solid #ccc; width: 100%; z-index: 10; border-radius: 4px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
.suggestion-item { padding: 8px; cursor: pointer; }
.suggestion-item:hover { background: #f1f3f4; }
.memo-card { border: 1px solid #dadce0; border-radius: 8px; padding: 16px; margin-bottom: 12px; background: #fff; }
.memo-meta { display: flex; justify-content: space-between; color: #5f6368; font-size: 0.8rem; margin-bottom: 8px; }
.sync-indicator { color: #f2994a; font-weight: bold; }
.truncated-text { white-space: pre-wrap; margin: 0 0 8px 0; color: #3c4043; }
.btn-link { background: none; border: none; color: #1a73e8; padding: 0; cursor: pointer; text-decoration: underline; font-size: 0.9rem; }
.markdown-body :deep(a) { color: #1a73e8; text-decoration: underline; }
</style>
EOF

echo "All files written successfully! Run 'npm install' to setup your code node dependencies."

