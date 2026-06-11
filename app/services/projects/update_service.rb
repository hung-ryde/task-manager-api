module Projects
  class UpdateService < ApplicationService
    attr_reader :project

    def initialize(project:, attributes:)
      super()
      @project = project
      @attributes = attributes
    end

    def call
      collect_errors(project) unless project.update(attributes)
      self
    end

    private

    attr_reader :attributes
  end
end
