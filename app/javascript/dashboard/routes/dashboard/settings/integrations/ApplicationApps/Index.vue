<script>
import { mapGetters } from 'vuex';
import { useAlert } from 'dashboard/composables';
import ApplicationAppModal from './ApplicationAppModal.vue';
import ApplicationAppsRow from './ApplicationAppsRow.vue';
import globalConfigMixin from 'shared/mixins/globalConfigMixin';
import BaseSettingsHeader from '../../components/BaseSettingsHeader.vue';
import NextButton from 'dashboard/components-next/button/Button.vue';

export default {
  components: {
    BaseSettingsHeader,
    ApplicationAppModal,
    ApplicationAppsRow,
    NextButton,
  },
  mixins: [globalConfigMixin],
  data() {
    return {
      loading: {},
      showApplicationAppPopup: false,
      showDeleteConfirmationPopup: false,
      selectedApp: {},
      mode: 'CREATE',
    };
  },
  computed: {
    ...mapGetters({
      records: 'applicationApps/getRecords',
      uiFlags: 'applicationApps/getUIFlags',
    }),
    tableHeaders() {
      return [
        this.$t('INTEGRATION_SETTINGS.APPLICATION_APPS.LIST.TABLE_HEADER.NAME'),
        this.$t(
          'INTEGRATION_SETTINGS.APPLICATION_APPS.LIST.TABLE_HEADER.ENDPOINT'
        ),
      ];
    },
  },
  mounted() {
    this.$store.dispatch('applicationApps/get');
  },
  methods: {
    toggleApplicationAppPopup() {
      this.showApplicationAppPopup = !this.showApplicationAppPopup;
      this.selectedApp = {};
    },
    openDeletePopup(response) {
      this.showDeleteConfirmationPopup = true;
      this.selectedApp = response;
    },
    openCreatePopup() {
      this.mode = 'CREATE';
      this.selectedApp = {};
      this.showApplicationAppPopup = true;
    },
    closeDeletePopup() {
      this.showDeleteConfirmationPopup = false;
    },
    editApp(app) {
      this.loading[app.id] = true;
      this.mode = 'UPDATE';
      this.selectedApp = app;
      this.showApplicationAppPopup = true;
    },
    confirmDeletion() {
      this.loading[this.selectedApp.id] = true;
      this.closeDeletePopup();
      this.deleteApp(this.selectedApp.id);
    },
    async deleteApp(id) {
      try {
        await this.$store.dispatch('applicationApps/delete', id);
        useAlert(
          this.$t('INTEGRATION_SETTINGS.APPLICATION_APPS.DELETE.API_SUCCESS')
        );
      } catch (error) {
        useAlert(this.$t('INTEGRATION_SETTINGS.APPLICATION_APPS.DELETE.API_ERROR'));
      } finally {
        this.loading[id] = false;
      }
    },
  },
};
</script>

<template>
  <div class="flex flex-col flex-1 gap-8 overflow-auto">
    <BaseSettingsHeader
      :title="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.TITLE')"
      :description="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.DESCRIPTION')"
      :link-text="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.LEARN_MORE')"
      feature-name="application_apps"
      :back-button-label="$t('INTEGRATION_SETTINGS.HEADER')"
    >
      <template #actions>
        <NextButton
          icon="i-lucide-circle-plus"
          :label="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.HEADER_BTN_TXT')"
          @click="openCreatePopup"
        />
      </template>
    </BaseSettingsHeader>
    <div class="w-full overflow-x-auto text-n-slate-11">
      <p
        v-if="!uiFlags.isFetching && !records.length"
        class="flex flex-col items-center justify-center h-full"
      >
        {{ $t('INTEGRATION_SETTINGS.APPLICATION_APPS.LIST.404') }}
      </p>
      <woot-loading-state
        v-if="uiFlags.isFetching"
        :message="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.LIST.LOADING')"
      />
      <table
        v-if="!uiFlags.isFetching && records.length"
        class="min-w-full divide-y divide-n-weak"
      >
        <thead>
          <th
            v-for="thHeader in tableHeaders"
            :key="thHeader"
            class="py-4 ltr:pr-4 rtl:pl-4 font-semibold text-left text-n-slate-11"
          >
            {{ thHeader }}
          </th>
        </thead>
        <tbody class="divide-y divide-n-weak">
          <ApplicationAppsRow
            v-for="(applicationAppItem, index) in records"
            :key="applicationAppItem.id"
            :index="index"
            :app="applicationAppItem"
            @edit="editApp"
            @delete="openDeletePopup"
          />
        </tbody>
      </table>
    </div>

    <ApplicationAppModal
      v-if="showApplicationAppPopup"
      :show="showApplicationAppPopup"
      :mode="mode"
      :selected-app-data="selectedApp"
      @close="toggleApplicationAppPopup"
    />

    <woot-delete-modal
      :show.sync="showDeleteConfirmationPopup"
      :on-close="closeDeletePopup"
      :on-confirm="confirmDeletion"
      :title="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.DELETE.CONFIRM.TITLE')"
      :message="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.DELETE.CONFIRM.MESSAGE')"
      :confirm-text="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.DELETE.CONFIRM.YES')"
      :reject-text="$t('INTEGRATION_SETTINGS.APPLICATION_APPS.DELETE.CONFIRM.NO')"
    />
  </div>
</template>
