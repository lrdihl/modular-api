class BaseEvent
  attr_reader :payload, :occurred_at

  def initialize(payload = {})
    @payload    = payload
    @occurred_at = Time.current
    freeze
  end

  def event_name
    self.class.name
  end
end