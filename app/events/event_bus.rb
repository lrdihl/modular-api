class EventBus
  @subscribers = Hash.new { |h, k| h[k] = [] }

  class << self
    def subscribe(event_class, handler)
      @subscribers[event_class.name] << handler
    end

    def publish(event)
      @subscribers[event.class.name].each do |handler|
        handler.call(event)
      end
    end

    def reset!
      @subscribers = Hash.new { |h, k| h[k] = [] }
    end
  end
end