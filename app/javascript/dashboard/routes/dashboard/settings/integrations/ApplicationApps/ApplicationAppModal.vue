<script>
import { useVuelidate } from '@vuelidate/core';
import { required, url } from '@vuelidate/validators';
import { useAlert } from 'dashboard/composables';

import NextButton from 'dashboard/components-next/button/Button.vue';

export default {
  components: {
    NextButton,
  },
  props: {
    show: {
      type: Boolean,
      default: false,
    },
    mode: {
      type: String,
      default: 'create',
    },
    selectedAppData: {
      type: Object,
      default: () => ({}),
    },
  },
  emits: ['close'],
  setup() {
    return { v$: useVuelidate() };
  },
  validations: {
    app: {
      title: { required },
      icon: { required },
      access_level: { required },
      content: {
        type: { required },
        url: { required, url },
      },
    },
  },
  data() {
    return {
      isLoading: false,
      app: {
        title: '',
        icon: 'i-lucide-external-link',
        access_level: 'all',
        content: {
          type: 'frame',
          url: '',
        },
      },
      iconOptions: [
        { value: 'i-lucide-external-link', label: 'External Link' },
        { value: 'i-lucide-globe', label: 'Globe' },
        { value: 'i-lucide-monitor', label: 'Monitor' },
        { value: 'i-lucide-layout-dashboard', label: 'Dashboard' },
        { value: 'i-lucide-settings', label: 'Settings' },
        { value: 'i-lucide-tool', label: 'Tool' },
        { value: 'i-lucide-chart-bar', label: 'Chart' },
        { value: 'i-lucide-database', label: 'Database' },
        { value: 'i-lucide-users', label: 'Users' },
        { value: 'i-lucide-file-text', label: 'Document' },
      ],
      accessLevelOptions: [],
    };
  },
  computed: {
    header() {
      return this.$t(`INTEGRATION_SETTINGS.APPLICATION_APPS.${this.mode}.HEADER`);
    },
    submitButtonLabel() {
      return this.$t(
        `INTEGRATION_SETTINGS.APPLICATION_APPS.${this.mode}.FORM_SUBMIT`
      );
    },
    accessLevelOptions() {
      return [
        { value: 'all', label: this.$t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.ACCESS_LEVEL.ALL') },
        { value: 'administrators', label: this.$t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.ACCESS_LEVEL.ADMINISTRATORS') },
        { value: 'agents', label: this.$t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.ACCESS_LEVEL.AGENTS') },
      ];
    },
  },
  mounted() {
    if (this.mode === 'UPDATE' && this.selectedAppData) {
      this.app.title = this.selectedAppData.title;
      this.app.icon = this.selectedAppData.icon || 'i-lucide-external-link';
      // Map the enum value from backend to frontend value
      this.app.access_level = this.selectedAppData.access_level || 'all';
      this.app.content = this.selectedAppData.content[0];
    }
  },
  methods: {
    closeModal() {
      // Reset the data once closed
      this.app = {
        title: '',
        icon: 'i-lucide-external-link',
        access_level: 'all',
        content: { type: 'frame', url: '' },
      };
      this.$emit('close');
    },
    async submit() {
      try {
        this.v$.$touch();
        if (this.v$.$invalid) {
          return;
        }

        const action = this.mode.toLowerCase();
        const payload = {
          title: this.app.title,
          icon: this.app.icon,
          access_level: this.app.access_level,
          content: [this.app.content],
        };

        if (action === 'update') {
          payload.id = this.selectedAppData.id;
        }

        this.isLoading = true;
        await this.$store.dispatch(`applicationApps/${action}`, payload);
        useAlert(
          this.$t(
            `INTEGRATION_SETTINGS.APPLICATION_APPS.${this.mode}.API_SUCCESS`
          )
        );
        this.closeModal();
      } catch (err) {
        useAlert(
          this.$t(`INTEGRATION_SETTINGS.APPLICATION_APPS.${this.mode}.API_ERROR`)
        );
      } finally {
        this.isLoading = false;
      }
    },
  },
};
</script>

<template>
  <woot-modal :show="show" :on-close="closeModal">
    <div class="flex flex-col h-auto overflow-auto">
      <woot-modal-header :header-title="header" />
      <form class="w-full" @submit.prevent="submit">
        <woot-input
          v-model="app.title"
          :class="{ error: v$.app.title.$error }"
          class="w-full"
          :label="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.TITLE.LABEL')"
          :placeholder="
            $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.TITLE.PLACEHOLDER')
          "
          :error="
            v$.app.title.$error
              ? $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.TITLE.ERROR')
              : null
          "
          data-testid="app-title"
          @input="v$.app.title.$touch"
          @blur="v$.app.title.$touch"
        />
        <woot-input
          v-model="app.content.url"
          :class="{ error: v$.app.content.url.$error }"
          class="w-full"
          :label="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.URL.LABEL')"
          :placeholder="
            $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.URL.PLACEHOLDER')
          "
          :error="
            v$.app.content.url.$error
              ? $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.URL.ERROR')
              : null
          "
          data-testid="app-url"
          @input="v$.app.content.url.$touch"
          @blur="v$.app.content.url.$touch"
        />

        <div class="w-full">
          <label class="block text-sm font-medium text-n-slate-11 mb-1">
            {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.ICON.LABEL') }}
          </label>
          <select
            v-model="app.icon"
            :class="{ error: v$.app.icon.$error }"
            class="w-full px-3 py-2 border border-n-weak rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
            @change="v$.app.icon.$touch"
          >
            <option
              v-for="option in iconOptions"
              :key="option.value"
              :value="option.value"
            >
              {{ option.label }}
            </option>
          </select>
          <span v-if="v$.app.icon.$error" class="text-red-500 text-sm">
            {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.ICON.ERROR') }}
          </span>
        </div>

        <div class="w-full">
          <label class="block text-sm font-medium text-n-slate-11 mb-1">
            {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.ACCESS_LEVEL.LABEL') }}
          </label>
          <select
            v-model="app.access_level"
            :class="{ error: v$.app.access_level.$error }"
            class="w-full px-3 py-2 border border-n-weak rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
            @change="v$.app.access_level.$touch"
          >
            <option
              v-for="option in accessLevelOptions"
              :key="option.value"
              :value="option.value"
            >
              {{ option.label }}
            </option>
          </select>
          <span v-if="v$.app.access_level.$error" class="text-red-500 text-sm">
            {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.ACCESS_LEVEL.ERROR') }}
          </span>
        </div>
        <div class="flex flex-row justify-end w-full gap-2 px-0 py-2">
          <NextButton
            faded
            slate
            type="reset"
            :label="
              $t(`INTEGRATION_SETTINGS.APPLICATION_APPS.${mode}.FORM_CANCEL`)
            "
            @click.prevent="closeModal"
          />
          <NextButton
            type="submit"
            :label="submitButtonLabel"
            :disabled="v$.$invalid"
            :is-loading="isLoading"
          />
        </div>
      </form>
    </div>
  </woot-modal>
</template>
