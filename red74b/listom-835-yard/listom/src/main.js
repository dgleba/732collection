import { createApp } from 'vue';
import App from './App.vue';
import { VueQueryPlugin } from '@tanstack/vue-query';
import { queryClient } from './queryClient';

const app = createApp(App);

app.use(VueQueryPlugin, { queryClient });
app.mount('#app');
