import React from 'react';
import { Content, Header, Page } from '@backstage/core-components';
import { configApiRef, useApi } from '@backstage/core-plugin-api';

export const MissionControlPage = () => {
  const config = useApi(configApiRef);
  const mcUrl = config.getOptionalString('missionControl.url') || '/api/proxy/mc';

  return (
    <Page themeId="dashboard">
      <Header title="Mission Control" />
      <Content>
        <iframe
          src={mcUrl}
          title="Mission Control"
          style={{
            width: '100%',
            height: 'calc(100vh - 200px)',
            border: 'none',
          }}
        />
      </Content>
    </Page>
  );
};
