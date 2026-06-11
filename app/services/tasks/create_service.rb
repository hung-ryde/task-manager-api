module Tasks
  class CreateService < ApplicationService
    attr_reader :task

    def initialize(project:, attributes:)
      super()
      @project = project
      @attributes = attributes
    end

    def call
      @task = project.tasks.new(attributes)
      collect_errors(task) unless task.save
      self
    end

    private

    attr_reader :project, :attributes
  end
end
