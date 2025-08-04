class Api::V1::Accounts::ApplicationAppsController < Api::V1::Accounts::BaseController
  before_action :fetch_application_apps, except: [:create]
  before_action :fetch_application_app, only: [:show, :update, :destroy]

  def index; end

  def show; end

  def create
    @application_app = Current.account.application_apps.create!(
      permitted_payload.merge(user_id: Current.user.id)
    )
  end

  def update
    @application_app.update!(permitted_payload)
  end

  def destroy
    @application_app.destroy!
    head :no_content
  end

  private

  def fetch_application_apps
    @application_apps = Current.account.application_apps.accessible_by(Current.user)
  end

  def fetch_application_app
    @application_app = @application_apps.find(permitted_params[:id])
  end

  def permitted_payload
    params.require(:application_app).permit(
      :title,
      :icon,
      :access_level,
      content: [:url, :type]
    )
  end

  def permitted_params
    params.permit(:id)
  end
end
