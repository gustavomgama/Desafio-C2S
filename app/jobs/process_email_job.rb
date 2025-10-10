class ProcessEmailJob
  include Sidekiq::Job

  sidekiq_options queue: :email_processing,
                  retry: 3,
                  dead: true

  sidekiq_retry_in do |count, exception|
    case count
    when 0
      30.minutes.to_i
    when 1
      1.hour.to_i
    when 2
      2.hours.to_i
    else
      :kill
    end
  end

  debugger
  def perform
    # processor =
    # EmailProcessor.new(email_data, eml_file).process
    # result = processor.process

    # unless result[:success]
    #   raise ProcessingError, "Failed to process email: #{result[:message]}"
    # end

    # rescue StandardError => e
    #   raise e
  end

  # class ProcessingError < StandardError; end
end
