# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s
  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Super Blog - API V1',
        version: 'v1'
      },
      paths: {},
      servers: [
        {
          url: 'http://{defaultHost}',
          variables: {
            defaultHost: {
              default: 'localhost:8080'
            }
          }
        }
      ],
      components: {
        securitySchemes: {
          "Bearer": {
            type: :http,
            scheme: :bearer,
            bearerFormat: "JWT"
          }
        },
        schemas: {
          recover_password: {
            type: "object",
            properties: {
              data: {
                type: "object",
                properties: {
                  attributes: {
                    type: "object",
                    properties: {
                      email_address: { type: "string", example: "test@email.com" }
                    },
                    required: [ :email_address ]
                  }
                }
              }
            }
          },
          post: {
            type: :object,
            properties: {
              data: {
                type: :object,
                properties: {
                  attributes: {
                    type: :object,
                    properties: {
                      title: { type: :string },
                      body: { type: :string },
                      ip_address: { type: :string, nullable: true },
                      email_address: { type: :string, nullable: true },
                      password: { type: :string, nullable: true }
                    },
                    required: [ :title, :body ]
                  }
                }
              }
            }
          },
          rate: {
            type: :object,
            properties: {
              data: {
                type: :object,
                properties: {
                  attributes: {
                    type: :object,
                    properties: {
                      post_id: { type: :integer, example: 1, description: "ID of the post to rate" },
                      value: { type: :integer, minimum: 1, maximum: 5, example: 5, description: "Rating value between 1 and 5" }
                    },
                    required: [ :post_id, :value ]
                  }
                }
              }
            }
          },
          sessions: {
            type: :object,
            properties: {
              data: {
                type: :object,
                properties: {
                  attributes: {
                    type: :object,
                    properties: {
                      email_address: { type: :string, example: "test@gmail.com" },
                      password: { type: :string, example: "password" }
                    }
                  }
                }
              }
            }
          },
          user: {
            type: :object,
            properties: {
              data: {
                type: :object,
                properties: {
                  attributes: {
                    type: :object,
                    properties: {
                      email_address: { type: :string, example: "test@gmail.com" },
                      password: { type: :string, example: "password" }
                    },
                    required: [ :email_address, :password ]
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  config.openapi_format = :yaml
end
