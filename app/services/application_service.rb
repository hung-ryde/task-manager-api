class ApplicationService
  attr_reader :errors

  def self.call(...)
    new(...).call
  end

  def initialize
    @errors = []
  end

  def success?
    errors.empty?
  end

  private

  def collect_errors(record)
    record.errors.each { |error| errors << error }
  end
end
