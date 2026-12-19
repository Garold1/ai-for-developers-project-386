import { defineConfig } from '@hey-api/openapi-ts'

export default defineConfig({
  input: '../openapi/typespec/openapi.yaml',
  output: 'src/api/generated',
})
