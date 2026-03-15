class MembershipsController < ApplicationController
  before_action :set_membership, only: [:show, :edit, :update, :destroy]

  def index
    @memberships = @current_organization.memberships.order(created_at: :desc)
  end

  def show
  end

  def new
    @membership = @current_organization.memberships.build
  end

  def create
    @membership = @current_organization.memberships.build(membership_params)
    
    if @membership.save
      redirect_to memberships_path, notice: 'Membership plan created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @membership.update(membership_params)
      redirect_to memberships_path, notice: 'Membership plan updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @membership.destroy
    redirect_to memberships_path, notice: 'Membership plan deleted successfully.'
  end

  private

  def set_membership
    @membership = @current_organization.memberships.find(params[:id])
  end

  def membership_params
    params.require(:membership).permit(:name, :price, :duration_value, :duration_unit, :description, :membership_type)
  end
end
