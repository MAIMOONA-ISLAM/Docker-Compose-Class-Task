import React, { useState, useEffect } from 'react'
import './App.css'

function App() {
  const [message, setMessage] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    fetchMessage()
  }, [])

  const fetchMessage = async () => {
    try {
      setLoading(true)
      const response = await fetch('http://localhost:5000/api/message')
      if (!response.ok) {
        throw new Error('Failed to fetch message')
      }
      const data = await response.json()
      setMessage(data.message)
      setError('')
    } catch (err) {
      setError('Error fetching message from backend')
      console.error('Error:', err)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="App">
      <header className="App-header">
        <h1>AI Docker App</h1>
        <div className="message-container">
          {loading && <p>Loading...</p>}
          {error && <p className="error">{error}</p>}
          {message && !loading && !error && (
            <div className="message">
              <h2>Backend Message:</h2>
              <p className="backend-message">{message}</p>
            </div>
          )}
        </div>
        <button onClick={fetchMessage} disabled={loading}>
          Refresh Message
        </button>
      </header>
    </div>
  )
}

export default App
