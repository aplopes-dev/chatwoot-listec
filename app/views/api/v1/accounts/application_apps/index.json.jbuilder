json.array! @application_apps do |application_app|
  json.partial! 'api/v1/models/application_app', formats: [:json], resource: application_app
end
