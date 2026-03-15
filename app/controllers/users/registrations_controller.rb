class Users::RegistrationsController < Devise::RegistrationsController
  layout 'auth'

  def create
    build_resource(sign_up_params)

    # Create organization in a transaction
    ActiveRecord::Base.transaction do
      @organization = Organization.create!(name: params[:organization_name])
      resource.organization = @organization
      resource.role = :gym_owner
      
      if resource.save
        yield resource if block_given?
        if resource.active_for_authentication?
          set_flash_message! :notice, :signed_up
          sign_up(resource_name, resource)
          respond_with resource, location: after_sign_up_path_for(resource)
        else
          set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
          expire_data_after_sign_in!
          respond_with resource, location: after_inactive_sign_up_path_for(resource)
        end
      else
        clean_up_passwords resource
        set_minimum_password_length
        render :new, status: :unprocessable_entity
        raise ActiveRecord::Rollback
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    clean_up_passwords resource
    set_minimum_password_length
    flash.now[:alert] = e.message
    render :new, status: :unprocessable_entity
  end

  private

  def sign_up_params
    params.require(:user).permit(:first_name, :last_name, :email, :password, :password_confirmation)
  end
end
