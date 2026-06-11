class TaskPolicy < ApplicationPolicy
  def index?
    ProjectPolicy.new(user, record).show?
  end

  def show?
    user.admin? || owner? || assigned?
  end

  def create?
    user.admin? || owner?
  end

  alias_method :update?, :create?
  alias_method :destroy?, :create?

  def update_status?
    user.admin? || owner? || assigned?
  end

  private

  def owner?
    record.project.owner_id == user.id
  end

  def assigned?
    record.assignee_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.all if user.admin?

      scope.joins(:project)
        .where("projects.owner_id = :user_id OR tasks.assignee_id = :user_id", user_id: user.id)
    end
  end
end
