import { frontendURL } from '../../../helper/URLHelper';
import ApplicationAppPage from './ApplicationAppPage.vue';

export const routes = [
  {
    path: frontendURL('accounts/:accountId/application-app/:appId'),
    name: 'application_app_page',
    component: ApplicationAppPage,
    props: route => ({
      appId: route.params.appId,
    }),
    meta: {
      permissions: ['administrator', 'agent', 'custom_role'],
    },
  },
];
