Devise::FailureApp.class_eval do
  def store_location!
    store_location_for(scope, attempted_path) if request.get? && !http_auth? && request.original_fullpath != '/cf_authorization_handler/'
  end

end