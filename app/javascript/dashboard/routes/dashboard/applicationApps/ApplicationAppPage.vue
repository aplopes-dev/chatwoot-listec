<script>
import { mapGetters } from 'vuex';
import ApplicationAppFrame from 'dashboard/components/widgets/ApplicationApp/Frame.vue';

export default {
  components: {
    ApplicationAppFrame,
  },
  props: {
    appId: {
      type: [String, Number],
      required: true,
    },
  },
  computed: {
    ...mapGetters({
      applicationApps: 'applicationApps/getRecords',
      currentChat: 'getSelectedChat',
    }),
    currentApp() {
      return this.applicationApps.find(app => app.id.toString() === this.appId.toString());
    },
    appTitle() {
      return this.currentApp?.title || 'Application App';
    },
    appConfig() {
      return this.currentApp?.content || [];
    },
  },
  mounted() {
    // Load application apps if not already loaded
    if (!this.applicationApps.length) {
      this.$store.dispatch('applicationApps/get');
    }
  },
};
</script>

<template>
  <div class="flex flex-col h-full w-full">
    <div class="flex items-center justify-between p-4 border-b border-n-weak bg-n-background w-full">
      <h1 class="text-lg font-semibold text-n-slate-12">
        {{ appTitle }}
      </h1>
    </div>
    <div class="flex-1 min-h-0 w-full">
      <ApplicationAppFrame
        v-if="currentApp"
        :config="appConfig"
        :current-chat="currentChat"
        :app-id="appId"
      />
      <div
        v-else
        class="flex items-center justify-center h-full w-full text-n-slate-11"
      >
        <p>{{ $t('APPLICATION_APPS.NOT_FOUND') }}</p>
      </div>
    </div>
  </div>
</template>
