# app/services/concerns/app_service.rb
# frozen_string_literal: true

module AppService
  extend ActiveSupport::Concern
  include ActiveModel::Model

  included do
    attr_reader :errors, :record
  end

  class_methods do
    def call(*args, **kwargs)
      service = new(*args, **kwargs)
      service.call
      service
    end
  end

  def initialize(*)
    @errors = ActiveModel::Errors.new(self)
    @record = nil
    @success = false
  end

  def success?
    @success
  end

  def failure?
    !success?
  end

  private

    def fail_with_record(record)
      @record = record
      @errors.copy!(record.errors)
      self
    end

    def fail_with_message(attribute = :base, message = "Something went wrong")
      error_holder = ErrorOnlyRecord.new
      error_holder.errors.add(attribute, message)
      @record = error_holder
      @errors.copy!(error_holder.errors)
      self
    end

    def succeed_with(record)
      @record = record
      @success = true
      self
    end

    class ErrorOnlyRecord
      attr_reader :errors

      def initialize
        @errors = ActiveModel::Errors.new(self)
      end
    end
end
