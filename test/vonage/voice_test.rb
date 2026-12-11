# typed: false
require_relative './test'

class Vonage::VoiceTest < Vonage::Test
  def calls
    Vonage::Voice.new(config)
  end

  def calls_uri
    'https://api.nexmo.com/v1/calls'
  end

  def call_uri
    'https://api.nexmo.com/v1/calls/' + call_uuid
  end

  def test_create_method
    params = {
      to: [{type: 'phone', number: '14843331234'}],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_with_optional_parameters
    params = {
      to: [{type: 'phone', number: '14843331234'}],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer'],
      event_url: ["https://example.com/event"],
      event_method: "POST",
      machine_detection: "hangup",
      length_timer: 60,
      ringing_timer: 30,
      return_cps_on_started: true
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_with_connect_to_phone_with_shaken_property
    params = {
      to: [
        {
          type: 'phone',
          number: '14843331234',
          shaken: "eyJhbGciOiJFUzI1NiIsInBwdCI6InNoYWtlbiIsInR5cCI6InBhc3Nwb3J0IiwieDV1IjoiaHR0cHM6Ly9jZXJ0LmV4YW1wbGUuY29tL3Bhc3Nwb3J0LnBlbSJ9.eyJhdHRlc3QiOiJBIiwiZGVzdCI6eyJ0biI6WyIxMjEyNTU1MTIxMiJdfSwiaWF0IjoxNjk0ODcwNDAwLCJvcmlnIjp7InRuIjoiMTQxNTU1NTEyMzQifSwib3JpZ2lkIjoiMTIzZTQ1NjctZTg5Yi0xMmQzLWE0NTYtNDI2NjE0MTc0MDAwIn0.MEUCIQCrfKeMtvn9I6zXjE2VfGEcdjC2sm5M6cPqBvFyV9XkpQIgLxlvLNmC8DJEKexXZqTZ;info=<https://stir-provider.example.net/cert.cer>;alg=ES256;ppt=shaken"
      }
      ],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_with_connect_to_sip_standard_headers
    params = {
      to: [
        {
          type: 'sip',
          uri: 'sip:rebekka@sip.example.com',
          headers: {
            location: 'New York',
            occupation: 'developer'
          },
          standard_headers: {
            'User-to-User' => '56a390f3d2b7310023a2;encoding=hex;purpose=foo;content=bar'
          }
        }
      ],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_with_connect_to_websocket
    params = {
      to: [
        {
          type: 'websocket',
          uri: 'wss://example.com/socket',
          :'Content-Type' => 'audio/l16;rate=16000'
        }
      ],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_with_connect_to_websocket_with_vonage_authorization_header
    params = {
      to: [
        {
          type: 'websocket',
          uri: 'wss://example.com/socket',
          :'Content-Type' => 'audio/l16;rate=16000',
          authorization: {
            type: 'vonage'
          }
        }
      ],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_with_connect_to_app_user
    params = {
      to: [
        {
          type: 'app',
          user: 'user-name',
        }
      ],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_with_connect_to_websocket_with_custom_authorization_header
    params = {
      to: [
        {
          type: 'websocket',
          uri: 'wss://example.com/socket',
          :'Content-Type' => 'audio/l16;rate=16000',
          authorization: {
            type: 'custom',
            value: 'Bearer abc123def456ghi789'
          }
        }
      ],
      from: {type: 'phone', number: '14843335555'},
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(params)
  end

  def test_create_method_raises_error_if_from_set_and_random_from_number_true
    params = {
      to: [{type: 'phone', number: '14843331234'}],
      from: {type: 'phone', number: '14843335555'},
      random_from_number: true,
      answer_url: ['https://example.com/answer']
    }

    exception = assert_raises {
      calls.create(params)
    }

    assert_instance_of Vonage::ClientError, exception
    assert_match "`from` should not be set if `random_from_number` is `true`", exception.message
  end

  def test_create_method_sets_random_from_number_to_true_if_from_not_set
    input_params = {
      to: [{type: 'phone', number: '14843331234'}],
      answer_url: ['https://example.com/answer']
    }

    request_params = {
      to: [{type: 'phone', number: '14843331234'}],
      random_from_number: true,
      answer_url: ['https://example.com/answer']
    }

    stub_request(:post, calls_uri).with(request(body: request_params)).to_return(response)

    assert_kind_of Vonage::Response, calls.create(input_params)
  end

  def test_list_method
    params = {status: 'completed'}

    stub_request(:get, calls_uri).with(request(query: params)).to_return(voice_response)

    response = calls.list(params)

    response.each{|resp| assert_kind_of Vonage::Voice::ListResponse, resp }
  end

  def test_get_method
    stub_request(:get, call_uri).with(request).to_return(response)

    assert_kind_of Vonage::Response, calls.get(call_uuid)
  end

  def test_update_method
    params = {action: 'hangup'}

    stub_request(:put, call_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.update(call_uuid, params)
  end

  def test_hangup_method
    params = {action: 'hangup'}

    stub_request(:put, call_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.hangup(call_uuid)
  end

  def test_mute_method
    params = {action: 'mute'}

    stub_request(:put, call_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.mute(call_uuid)
  end

  def test_unmute_method
    params = {action: 'unmute'}

    stub_request(:put, call_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.unmute(call_uuid)
  end

  def test_earmuff_method
    params = {action: 'earmuff'}

    stub_request(:put, call_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.earmuff(call_uuid)
  end

  def test_unearmuff_method
    params = {action: 'unearmuff'}

    stub_request(:put, call_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.unearmuff(call_uuid)
  end

  def test_transfer_method
    destination = {type: 'ncco', url: ['http://example.org/new-ncco.json']}

    params = {action: 'transfer', destination: destination}

    stub_request(:put, call_uri).with(request(body: params)).to_return(response)

    assert_kind_of Vonage::Response, calls.transfer(call_uuid, destination: destination)
  end

  def test_stream_method
    assert_kind_of Vonage::Voice::Stream, calls.stream
  end

  def test_talk_method
    assert_kind_of Vonage::Voice::Talk, calls.talk
  end

  def test_dtmf_method
    assert_kind_of Vonage::Voice::DTMF, calls.dtmf
  end

  def test_verify_webhook_token_method_with_valid_secret_passed_in
    verification = calls.verify_webhook_token(token: sample_webhook_token, signature_secret: sample_valid_signature_secret)

    assert_equal(true, verification)
  end

  def test_verify_webhook_token_method_with_valid_secret_in_config
    config.signature_secret = sample_valid_signature_secret
    verification = calls.verify_webhook_token(token: sample_webhook_token)

    assert_equal(true, verification)
  end

  def test_verify_webhook_token_method_with_invalid_secret
    verification = calls.verify_webhook_token(token: sample_webhook_token, signature_secret: sample_invalid_signature_secret)

    assert_equal(false, verification)
  end

  def test_verify_webhook_token_method_with_no_token
    assert_raises(ArgumentError) { calls.verify_webhook_token }
  end
end
