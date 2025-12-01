

import java.sql.*;

public class Main {

    public static void main(String[] args) {
    	
        // DB 접속 정보 (네 환경에 맞게 수정!)
        String ID = "team_project";          // 예: 계정
        String PWD = "teamproject";           // 예: 비밀번호
        String dburl = "jdbc:oracle:thin:@localhost:1521:xe";

        // 예시로 부서 필터 하나 둠 (null 이나 "ALL"이면 전체 조회)
        String dept = "MANAGEMENT";    // 또는 null, "ALL" 등

        // 기본 SQL
        String sql = "SELECT E.NAME AS ENAME, E.DEPARTMENT, " +
                     "       L.TOTAL_DAYS, L.USED_DAYS, " +
                     "       (L.TOTAL_DAYS - L.USED_DAYS) AS REMAIN " +
                     "FROM EMPLOYEE E " +
                     "JOIN EMPLOYEE_LEAVE L ON E.EMPLOYEE_ID = L.EMPLOYEE_ID ";

        // 부서 필터가 있으면 WHERE 추가
        if (dept != null && !dept.equals("ALL")) {
            sql += "WHERE E.DEPARTMENT = ? ";
        }

        try {
            // 1. 드라이버 로드
            Class.forName("oracle.jdbc.OracleDriver");

            // 2. 커넥션 + 3. PreparedStatement (try-with-resources 사용)
            try (Connection con = DriverManager.getConnection(dburl, ID, PWD);
                 PreparedStatement pstmt = con.prepareStatement(sql)) {

                // 부서 조건이 있을 때만 바인딩
                if (dept != null && !dept.equals("ALL")) {
                    pstmt.setString(1, dept);
                }

                // 4. 쿼리 실행
                try (ResultSet rs = pstmt.executeQuery()) {
                    // 5. 결과 출력
                    while (rs.next()) {
                        String name = rs.getString("ENAME");          // 별칭 사용
                        String department = rs.getString("DEPARTMENT");
                        double total = rs.getDouble("TOTAL_DAYS");
                        double used = rs.getDouble("USED_DAYS");
                        double remain = rs.getDouble("REMAIN");

                        System.out.println(
                            name + " / " + department +
                            " / total=" + total +
                            " / used=" + used +
                            " / remain=" + remain
                        );
                    }
                }
            }

        } catch (ClassNotFoundException e) {
            System.out.println("Oracle JDBC 드라이버를 찾을 수 없습니다.");
            e.printStackTrace();
        } catch (SQLException e) {
            System.out.println("SQL 처리 중 오류가 발생했습니다.");
            e.printStackTrace();
        }
    }
}
