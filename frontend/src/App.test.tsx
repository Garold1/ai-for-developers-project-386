import { MantineProvider } from '@mantine/core'
import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'
import App from './App'

function renderApp() {
  return render(
    <MantineProvider env="test">
      <App />
    </MantineProvider>,
  )
}

describe('application pages', () => {
  afterEach(() => {
    cleanup()
    window.history.replaceState({}, '', '/')
  })

  it('renders the English landing page and links to booking', () => {
    renderApp()

    expect(
      screen.getByRole('heading', {
        level: 1,
        name: 'Make time for a good conversation.',
      }),
    ).toBeInTheDocument()
    expect(
      screen.getByText(
        'Choose a time that works for you and schedule a call with the calendar owner.',
      ),
    ).toBeInTheDocument()
    expect(
      screen.getAllByRole('link', { name: /book a call|choose a time|go to booking/i }),
    ).toHaveLength(3)

    for (const link of screen.getAllByRole('link', {
      name: /book a call|choose a time|go to booking/i,
    })) {
      expect(link).toHaveAttribute('href', '/booking')
    }
  })

  it('shows a clear placeholder on the booking route', () => {
    window.history.replaceState({}, '', '/booking')
    renderApp()

    expect(
      screen.getByRole('heading', {
        level: 1,
        name: 'Booking is not available yet',
      }),
    ).toBeInTheDocument()
    expect(
      screen.getAllByRole('link', { name: 'Back to home' }),
    ).toHaveLength(2)
    for (const link of screen.getAllByRole('link', { name: 'Back to home' })) {
      expect(link).toHaveAttribute('href', '/')
    }
    expect(screen.queryByRole('button', { name: /confirm booking/i })).toBeNull()
  })
})
