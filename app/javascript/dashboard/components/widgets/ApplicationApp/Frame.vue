<script>
import LoadingState from 'dashboard/components/widgets/LoadingState.vue';

export default {
  components: {
    LoadingState,
  },
  props: {
    config: {
      type: Array,
      default: () => [],
    },
    currentChat: {
      type: Object,
      default: () => ({}),
    },
    appId: {
      type: [String, Number],
      required: true,
    },
  },
  data() {
    return {
      iframeLoading: true,
    };
  },
  computed: {
    applicationAppContext() {
      return {
        conversation: this.currentChat,
        contact: this.$store.getters['contacts/getContact'](this.contactId),
        currentAgent: this.currentAgent,
      };
    },
    contactId() {
      return this.currentChat?.meta?.sender?.id;
    },
    currentAgent() {
      const { id, name, email } = this.$store.getters.getCurrentUser;
      return { id, name, email };
    },
  },
  mounted() {
    window.addEventListener('message', this.triggerEvent);
  },
  unmounted() {
    window.removeEventListener('message', this.triggerEvent);
  },
  methods: {
    triggerEvent(event) {
      if (event.data === 'chatwoot-application-app:fetch-info') {
        this.onIframeLoad(0);
      }
    },
    getFrameId(index) {
      return `application-app--frame-${this.appId}-${index}`;
    },
    onIframeLoad(index) {
      const frameElement = document.getElementById(this.getFrameId(index));
      const eventData = { event: 'appContext', data: this.applicationAppContext };
      frameElement.contentWindow.postMessage(JSON.stringify(eventData), '*');
      this.iframeLoading = false;
    },
  },
};
</script>

<template>
  <div class="application-app--container">
    <div
      v-for="(configItem, index) in config"
      :key="index"
      class="application-app--list"
    >
      <LoadingState
        v-if="iframeLoading"
        :message="$t('APPLICATION_APPS.LOADING_MESSAGE')"
        class="application-app_loading-container"
      />
      <iframe
        v-if="configItem.type === 'frame' && configItem.url"
        :id="getFrameId(index)"
        :src="configItem.url"
        @load="() => onIframeLoad(index)"
      />
    </div>
  </div>
</template>

<style scoped>
.application-app--container,
.application-app--list,
.application-app--list iframe {
  height: 100%;
  width: 100%;
}

.application-app--list iframe {
  border: 0;
}

.application-app_loading-container {
  height: 100vh;
}
</style>
