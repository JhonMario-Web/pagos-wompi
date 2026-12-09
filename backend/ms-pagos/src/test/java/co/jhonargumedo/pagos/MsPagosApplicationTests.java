package co.jhonargumedo.pagos;

import org.junit.jupiter.api.Disabled;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest
@Disabled("Necesita PostgreSQL y RabbitMQ locales; se reemplaza por pruebas *IT con Testcontainers en el issue 13")
class MsPagosApplicationTests {

	@Test
	void contextLoads() {
	}

}
