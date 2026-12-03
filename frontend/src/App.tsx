import {
  Anchor,
  Box,
  Button,
  Container,
  Group,
  Paper,
  SimpleGrid,
  Stack,
  Text,
  Title,
} from '@mantine/core'

function HomePage() {
  return (
    <Box className="page-shell">
      <Container size="lg">
        <header className="site-header">
          <Anchor className="brand" href="/" underline="never">
            <span className="brand-mark" aria-hidden="true">
              C
            </span>
            <span>Call Calendar</span>
          </Anchor>
          <Group className="header-actions" gap="lg">
            <Anchor className="header-link" href="#how-it-works">
              How it works
            </Anchor>
            <Button component="a" href="/booking" radius="xl">
              Book a call
            </Button>
          </Group>
        </header>

        <main>
          <section className="hero">
            <Stack className="hero-copy" gap="lg">
              <Text className="eyebrow">A CALMER WAY TO CONNECT</Text>
              <Title className="hero-title" order={1}>
                Make time for a good conversation.
              </Title>
              <Text className="hero-description">
                Choose a time that works for you and schedule a call with the
                calendar owner.
              </Text>
              <Group gap="md">
                <Button
                  component="a"
                  href="/booking"
                  className="primary-cta"
                  radius="xl"
                  size="md"
                >
                  Choose a time
                </Button>
                <Anchor className="text-link" href="#how-it-works">
                  See how it works
                </Anchor>
              </Group>
            </Stack>

            <Paper className="conversation-card" radius="xl" shadow="sm">
              <div className="card-orbit orbit-one" aria-hidden="true" />
              <div className="card-orbit orbit-two" aria-hidden="true" />
              <div className="conversation-icon" aria-hidden="true">
                <span />
                <span />
              </div>
              <Text className="card-kicker">A LITTLE TIME, WELL SPENT</Text>
              <Title order={2} className="card-title">
                Your next conversation starts here.
              </Title>
              <Text className="card-description">
                A simple way to connect with the person behind the calendar.
              </Text>
            </Paper>
          </section>

          <section className="how-section" id="how-it-works">
            <div className="section-heading">
              <Text className="eyebrow">SIMPLE BY DESIGN</Text>
              <Title order={2}>A straightforward way to connect</Title>
            </div>
            <SimpleGrid cols={{ base: 1, sm: 3 }} spacing="lg">
              <article className="step-card">
                <Text className="step-number">01</Text>
                <Title order={3}>Find a time</Title>
                <Text c="dimmed">
                  Choose a time that fits your schedule.
                </Text>
              </article>
              <article className="step-card">
                <Text className="step-number">02</Text>
                <Title order={3}>Connect directly</Title>
                <Text c="dimmed">
                  Arrange a call with the calendar owner.
                </Text>
              </article>
              <article className="step-card">
                <Text className="step-number">03</Text>
                <Title order={3}>Have a conversation</Title>
                <Text c="dimmed">
                  Make room for the conversation that matters to you.
                </Text>
              </article>
            </SimpleGrid>
          </section>

          <section className="closing-cta">
            <div>
              <Title order={2}>Ready to make time?</Title>
              <Text>Take the first step toward a conversation.</Text>
            </div>
            <Button
              component="a"
              href="/booking"
              className="closing-button"
              radius="xl"
              size="md"
            >
              Go to booking
            </Button>
          </section>
        </main>
        <footer className="site-footer">
          <Text size="sm">Call Calendar</Text>
          <Text size="sm">Make time to connect.</Text>
        </footer>
      </Container>
    </Box>
  )
}

function BookingPage() {
  return (
    <Box className="page-shell booking-shell">
      <Container size="md">
        <header className="site-header">
          <Anchor className="brand" href="/" underline="never">
            <span className="brand-mark" aria-hidden="true">
              C
            </span>
            <span>Call Calendar</span>
          </Anchor>
          <Anchor className="header-link" href="/">
            Back to home
          </Anchor>
        </header>
        <main className="booking-main">
          <Paper className="booking-card" radius="xl" shadow="sm">
            <Text className="eyebrow">BOOK A CALL</Text>
            <Title order={1}>Booking is not available yet</Title>
            <Text className="booking-message">
              The booking calendar is not set up yet. Please check back later
              to choose a time to speak with the calendar owner.
            </Text>
            <Button component="a" href="/" radius="xl">
              Back to home
            </Button>
          </Paper>
        </main>
      </Container>
    </Box>
  )
}

function App() {
  const path = window.location.pathname.replace(/\/+$/, '') || '/'

  return path === '/booking' ? <BookingPage /> : <HomePage />
}

export default App
