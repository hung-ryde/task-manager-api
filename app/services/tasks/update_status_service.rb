module Tasks
  class UpdateStatusService < ApplicationService
    attr_reader :task

    def initialize(task:, status:)
      super()
      @task = task
      @status = status
    end

    def call
      collect_errors(task) unless task.update(status: status)
      self
    end

    private

    attr_reader :status
  end
end
