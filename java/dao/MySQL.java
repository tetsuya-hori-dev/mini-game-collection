package dao;

public interface MySQL {
	String DRIVER_CLASS = "com.mysql.cj.jdbc.Driver";
	String JDBC_URL
		= "jdbc:mysql://localhost:3305/tanakanoasobitaizen?characterEncoding=UTF-8";
	String DB_USER = "root";
	String DB_PASS = "your_password";
}
