import { useEffect } from 'react'
import { useNavigate } from 'react-router-dom'

// This page receives the OAuth2 redirect from Spring:
// /oauth2/callback?token=JWT&userId=X&email=EMAIL&role=ROLE
// AuthContext.useEffect handles the token extraction on every page load,
// so this page just waits briefly then redirects.
export function OAuthCallbackPage() {
  const navigate = useNavigate()

  useEffect(() => {
    // Give AuthContext time to process the URL params from useEffect
    const timer = setTimeout(() => {
      navigate('/', { replace: true })
    }, 100)
    return () => clearTimeout(timer)
  }, [navigate])

  return (
    <div className="flex min-h-screen items-center justify-center">
      <p className="text-muted-foreground text-sm">Đang xử lý đăng nhập...</p>
    </div>
  )
}
