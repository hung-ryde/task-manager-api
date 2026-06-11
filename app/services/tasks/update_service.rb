module Tasks
  class UpdateService < ApplicationService
    attr_reader :task

    def initialize(task:, attributes:)
      super()
      @task = task
      @attributes = attributes
    end

    def call
      collect_errors(task) unless task.update(attributes)
      self
    end

    private

    attr_reader :attributes
  end
end
