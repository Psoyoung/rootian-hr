package co.rootian.hr.config;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.context.annotation.Configuration;

@Configuration
@MapperScan("co.rootian.hr.domain.**.mapper")
public class MyBatisConfig {
}
