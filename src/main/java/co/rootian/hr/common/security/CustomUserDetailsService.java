package co.rootian.hr.common.security;

import co.rootian.hr.common.exception.BusinessException;
import co.rootian.hr.common.exception.ErrorCode;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class CustomUserDetailsService implements UserDetailsService {

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        // Phase 2에서 UserMapper 연결 예정
        throw new BusinessException(ErrorCode.COMMON_001, "사용자를 찾을 수 없습니다: " + email);
    }
}
