package co.rootian.hr.common.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.UUID;

@Slf4j
@Component
public class JwtTokenProvider {

    private final SecretKey secretKey;
    private final long accessExpirationSeconds;
    private final long refreshExpirationSeconds;
    private final long refreshKeepLoginSeconds;

    public JwtTokenProvider(
            @Value("${jwt.secret}") String secret,
            @Value("${jwt.access-expiration}") long accessExpirationSeconds,
            @Value("${jwt.refresh-expiration}") long refreshExpirationSeconds,
            @Value("${jwt.refresh-keep-login}") long refreshKeepLoginSeconds) {
        this.secretKey = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.accessExpirationSeconds = accessExpirationSeconds;
        this.refreshExpirationSeconds = refreshExpirationSeconds;
        this.refreshKeepLoginSeconds = refreshKeepLoginSeconds;
    }

    public String generateAccessToken(UserPrincipal principal) {
        Date now = new Date();
        Date expiry = new Date(now.getTime() + accessExpirationSeconds * 1000);

        return Jwts.builder()
                .subject(String.valueOf(principal.getUserSeq()))
                .claim("email", principal.getEmail())
                .claim("role", principal.getRoleCode())
                .claim("deptSeq", principal.getDeptSeq())
                .issuedAt(now)
                .expiration(expiry)
                .signWith(secretKey)
                .compact();
    }

    public String generateRefreshToken() {
        return UUID.randomUUID().toString().replace("-", "");
    }

    public long getRefreshExpirationSeconds(boolean keepLogin) {
        return keepLogin ? refreshKeepLoginSeconds : refreshExpirationSeconds;
    }

    public UserPrincipal parseAccessToken(String token) {
        Claims claims = parseClaims(token);
        Long userSeq = Long.valueOf(claims.getSubject());
        String email = claims.get("email", String.class);
        String role = claims.get("role", String.class);
        Number deptSeqNum = claims.get("deptSeq", Number.class);
        Long deptSeq = deptSeqNum != null ? deptSeqNum.longValue() : null;
        return new UserPrincipal(userSeq, email, role, deptSeq);
    }

    public boolean validateToken(String token) {
        try {
            parseClaims(token);
            return true;
        } catch (JwtException | IllegalArgumentException e) {
            log.debug("Invalid JWT token: {}", e.getMessage());
            return false;
        }
    }

    private Claims parseClaims(String token) {
        return Jwts.parser()
                .verifyWith(secretKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
