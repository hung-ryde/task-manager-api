module Projects
  class CreateService < ApplicationService
    attr_reader :project

    def initialize(owner:, attributes:)
      super()
      @owner = owner
      @attributes = attributes
    end

    def call
      @project = owner.owned_projects.new(attributes)
      collect_errors(project) unless project.save
      self
    end

    private

    attr_reader :owner, :attributes
  end
end
