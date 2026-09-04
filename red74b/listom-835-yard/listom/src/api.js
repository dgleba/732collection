
// const API_BASE = 'http://10.33.44.81:6567/api'; 


import axios from 'axios';

// Pull values directly from your .env file
const API_BASE = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000/api'; 
const API_KEY = import.meta.env.VITE_DRF_API_KEY;

export const api = axios.create({
  baseURL: API_BASE,
  headers: {
    'Authorization': `Api-Key ${API_KEY}`,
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