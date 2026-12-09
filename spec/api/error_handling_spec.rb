require 'spec_helper'

describe Api do
  include Api::Test::EndpointTest

  context 'method not allowed' do
    it 'returns a quiet 405 without logging an error' do
      expect(Api::Middleware.logger).not_to receive(:error)
      get '/api/subscriptions'
      expect(last_response.status).to eq 405
      expect(JSON.parse(last_response.body)['type']).to eq 'method_not_allowed'
    end
  end

  context 'new relic' do
    let(:error_collector) { NewRelic::Agent.instance.error_collector }

    [
      Grape::Exceptions::MethodNotAllowed,
      Grape::Exceptions::Halt,
      Grape::Exceptions::Validation,
      Grape::Exceptions::ValidationErrors
    ].each do |klass|
      it "ignores #{klass} client errors" do
        expect(error_collector.ignore?(klass.allocate)).to be true
      end
    end

    it 'does not ignore other errors' do
      expect(error_collector.ignore?(RuntimeError.new('boom'))).to be false
    end
  end
end
