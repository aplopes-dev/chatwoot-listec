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
        content: {
          type: 'frame',
          url: '',
        },
      },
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
  },
  mounted() {
    if (this.mode === 'UPDATE' && this.selectedAppData) {
      this.app.title = this.selectedAppData.title;
      this.app.content = this.selectedAppData.content[0];
    }
  },
  methods: {
    closeModal() {
      // Reset the data once closed
      this.app = {
        title: '',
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
  <woot-modal :show.sync="show" :on-close="closeModal">
    <woot-modal-header :header-title="header" />
    <form class="flex flex-col w-full" @submit.prevent="submit">
      <div class="w-full">
        <label :class="{ error: v$.app.title.$error }">
          {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.TITLE.LABEL') }}
          <input
            v-model.trim="app.title"
            type="text"
            :placeholder="
              $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.TITLE.PLACEHOLDER')
            "
            @blur="v$.app.title.$touch"
          />
          <span v-if="v$.app.title.$error" class="message">
            {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.TITLE.ERROR') }}
          </span>
        </label>
      </div>

      <div class="w-full">
        <label :class="{ error: v$.app.content.url.$error }">
          {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.URL.LABEL') }}
          <input
            v-model.trim="app.content.url"
            type="url"
            :placeholder="
              $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.URL.PLACEHOLDER')
            "
            @blur="v$.app.content.url.$touch"
          />
          <span v-if="v$.app.content.url.$error" class="message">
            {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.URL.ERROR') }}
          </span>
        </label>
      </div>

      <div class="flex flex-row justify-end gap-2 py-2 px-0 w-full">
        <NextButton
          :button-text="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.FORM.CANCEL')"
          variant="clear"
          @click="closeModal"
        />
        <NextButton
          type="submit"
          :button-text="submitButtonLabel"
          :loading="isLoading"
        />
      </div>
    </form>
  </woot-modal>
</template>
