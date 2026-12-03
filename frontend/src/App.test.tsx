import { render, screen } from '@testing-library/react'
import { MantineProvider } from '@mantine/core'
import { describe, expect, it } from 'vitest'
import App from './App'

describe('application shell', () => {
  it('renders the calendar app heading', () => {
    render(
      <MantineProvider env="test">
        <App />
      </MantineProvider>,
    )

    expect(
      screen.getByRole('heading', { level: 1, name: 'Календарь звонков' }),
    ).toBeInTheDocument()
  })
})
