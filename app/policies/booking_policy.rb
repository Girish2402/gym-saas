class BookingPolicy < ApplicationPolicy
  def create?
    user.can_manage_classes?
  end

  def destroy?
    user.can_manage_classes?
  end

  class Scope < Scope
    def resolve
      scope.where(organization_id: user.organization_id)
    end
  end
end
