package co.rootian.hr.common.security;

import lombok.Getter;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;

@Getter
public class UserPrincipal implements UserDetails {

    private final Long userSeq;
    private final String email;
    private final String roleCode;
    private final Long deptSeq;

    public UserPrincipal(Long userSeq, String email, String roleCode, Long deptSeq) {
        this.userSeq = userSeq;
        this.email = email;
        this.roleCode = roleCode;
        this.deptSeq = deptSeq;
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of(new SimpleGrantedAuthority("ROLE_" + roleCode));
    }

    @Override
    public String getPassword() {
        return null;
    }

    @Override
    public String getUsername() {
        return email;
    }

    public boolean hasRole(String role) {
        return roleCode.equals(role);
    }
}
