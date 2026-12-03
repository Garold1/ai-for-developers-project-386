import { Container, Stack, Text, Title } from '@mantine/core'

function App() {
  return (
    <Container size="sm" py="xl">
      <Stack>
        <Title order={1}>Календарь звонков</Title>
        <Text c="dimmed">Каркас приложения готов.</Text>
      </Stack>
    </Container>
  )
}

export default App
