class ProjectPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    user.admin? || owner? || record.tasks.exists?(assignee_id: user.id)
  end

  def create?
    true
  end

  def update?
    user.admin? || owner?
  end

  alias_method :destroy?, :update?

  private

  def owner?
    record.owner_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.all if user.admin?

      scope.left_joins(:tasks)
        .where("projects.owner_id = :user_id OR tasks.assignee_id = :user_id", user_id: user.id)
        .distinct
    end
  end
end
