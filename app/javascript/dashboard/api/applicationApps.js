import ApiClient from './ApiClient';

class ApplicationAppsAPI extends ApiClient {
  constructor() {
    super('application_apps', { accountScoped: true });
  }
}

export default new ApplicationAppsAPI();
