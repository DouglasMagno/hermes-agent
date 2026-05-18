import {
  createFrontendPlugin as cfp,
  PageBlueprint,
  NavItemBlueprint,
} from '@backstage/frontend-plugin-api';
import { configApiRef } from '@backstage/core-plugin-api';

export const missionControlPlugin = cfp({
  id: 'mission-control',
  extensions: [
    PageBlueprint.make({
      name: 'page',
      params: {
        defaultPath: '/mission-control',
        loader: () => import('./components/MissionControlPage').then(m => m.MissionControlPage),
      },
    }),
    NavItemBlueprint.make({
      name: 'nav',
      params: {
        title: 'Mission Control',
        icon: 'Dashboard',
        path: '/mission-control',
      },
    }),
  ],
});
