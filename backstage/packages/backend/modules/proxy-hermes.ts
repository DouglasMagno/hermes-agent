import {
  createBackendModule,
} from '@backstage/backend-plugin-api';
import {
  proxyEndpointsExtensionPoint,
} from '@backstage/plugin-proxy-node/alpha';

export default createBackendModule({
  pluginId: 'proxy',
  moduleId: 'hermes-endpoints',
  register(reg) {
    reg.registerInit({
      deps: {
        endpoints: proxyEndpointsExtensionPoint,
      },
      async init({ endpoints }) {
        endpoints.addProxyEndpoints({
          '/kanban': {
            target: 'http://localhost:9119',
            credentials: 'dangerously-allow-cors',
          },
          '/mc': {
            target: 'http://localhost:3000',
            credentials: 'dangerously-allow-cors',
          },
        });
      },
    });
  },
});
