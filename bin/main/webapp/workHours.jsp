<%@ page contentType="text/html; charset=utf-8" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>근무 시간 관리</title>
    <style>
        /* Toss Style CSS (기존 유지) */
        body { margin: 0; padding: 0; background-color: #f2f4f6; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; color: #191f28; }
        .container { max-width: 800px; margin: 40px auto; padding: 0 20px; }
        .card { background: white; border-radius: 24px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.03); margin-bottom: 20px; }
        h2 { font-size: 24px; font-weight: 700; margin-bottom: 20px; }
        
        /* Filter Section */
        .filter-box { display: flex; flex-direction: column; gap: 20px; } /* 간격 조금 늘림 */
        .radio-group { display: flex; gap: 10px; flex-wrap: wrap; }
        .radio-label {
            cursor: pointer; padding: 10px 18px; border-radius: 12px; background-color: #f2f4f6; 
            color: #4e5968; font-weight: 600; font-size: 15px; transition: 0.2s;
        }
        input[type="radio"] { display: none; }
        input[type="radio"]:checked + .radio-label { background-color: #3182f6; color: white; }
        
        .input-row { display: flex; flex-wrap: wrap; gap: 15px; align-items: center; justify-content: space-between; }
        .input-group { display: flex; align-items: center; gap: 10px; }
        
        /* 입력창 스타일 통일 */
        input[type="number"], input[type="date"] {
            padding: 12px; border-radius: 12px; border: 1px solid #d1d6db; font-size: 15px; outline: none; color: #191f28; font-family: inherit;
        }
        input[type="number"] { width: 80px; }
        input[type="date"] { width: 140px; }

        .label-text { font-weight: 600; color: #4e5968; font-size: 15px; }

        button.search-btn {
            background-color: #3182f6; color: white; border: none; padding: 12px 24px; border-radius: 12px;
            font-size: 16px; font-weight: 700; cursor: pointer;
        }
        button.search-btn:hover { background-color: #1b64da; }

        /* Table Section */
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th { text-align: left; color: #8b95a1; font-weight: 500; padding: 12px 8px; border-bottom: 1px solid #e5e8eb; }
        td { padding: 16px 8px; border-bottom: 1px solid #f2f4f6; font-size: 16px; }
        .emp-name { font-weight: 700; font-size: 17px; }
        .emp-dept { font-size: 13px; color: #8b95a1; margin-top: 4px; }
        .work-time { color: #3182f6; font-weight: 700; font-size: 18px; }
        .badge { display: inline-block; padding: 4px 8px; border-radius: 6px; font-size: 12px; font-weight: 600; background-color: #e8f3ff; color: #3182f6; }
    </style>
</head>
<body>
    <div class="container">
        <div class="card">
            <h2>📊 부서별 근무 시간 조회</h2>
            <form action="workHours.jsp" method="get">
                <div class="filter-box">
                    <div class="radio-group">
                        <label>
                            <input type="radio" name="dept" value="ALL" <%= "ALL".equals(request.getParameter("dept")) || request.getParameter("dept") == null ? "checked" : "" %>>
                            <span class="radio-label">전체</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="MANAGEMENT" <%= "MANAGEMENT".equals(request.getParameter("dept")) ? "checked" : "" %>>
                            <span class="radio-label">경영관리</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="MARKETING" <%= "MARKETING".equals(request.getParameter("dept")) ? "checked" : "" %>>
                            <span class="radio-label">마케팅</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="RESEARCH" <%= "RESEARCH".equals(request.getParameter("dept")) ? "checked" : "" %>>
                            <span class="radio-label">연구소</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="DEVELOPMENT" <%= "DEVELOPMENT".equals(request.getParameter("dept")) ? "checked" : "" %>>
                            <span class="radio-label">개발팀</span>
                        </label>
                    </div>

                    <div class="input-row">
                        <div class="input-group">
                            <span class="label-text">기간:</span>
                            <input type="date" name="startDate" value="<%= request.getParameter("startDate") == null ? "" : request.getParameter("startDate") %>">
                            <span class="label-text">~</span>
                            <input type="date" name="endDate" value="<%= request.getParameter("endDate") == null ? "" : request.getParameter("endDate") %>">
                        </div>

                        <div class="input-group">
                            <span class="label-text">최소:</span>
                            <input type="number" name="minHours" value="<%= request.getParameter("minHours") == null ? "0" : request.getParameter("minHours") %>" placeholder="0">
                            <span class="label-text">H 이상</span>
                            <button type="submit" class="search-btn">조회</button>
                        </div>
                    </div>
                </div>
            </form>
        </div>

        <div class="card">
            <table>
                <thead>
                    <tr>
                        <th>직원 정보</th>
                        <th style="text-align: right;">총 근무 시간</th>
                        <th style="text-align: right;">상태</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    // 파라미터 받기
                    String dept = request.getParameter("dept");
                    String minHoursStr = request.getParameter("minHours");
                    String startDate = request.getParameter("startDate"); // YYYY-MM-DD
                    String endDate = request.getParameter("endDate");     // YYYY-MM-DD
                    
                    int minHours = (minHoursStr == null || minHoursStr.equals("")) ? 0 : Integer.parseInt(minHoursStr);

                    Connection conn = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;

                    try {
                        Class.forName("oracle.jdbc.driver.OracleDriver");
                        conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

                        // [SQL 생성 로직]
                        String sql = "SELECT E.NAME, E.DEPARTMENT, ROUND(SUM((A.TIME_OUT - A.TIME_IN) * 24), 1) AS TOTAL " +
                                     "FROM EMPLOYEE E " +
                                     "JOIN ATTENDANCE A ON E.EMPLOYEE_ID = A.EMPLOYEE_ID " +
                                     "WHERE A.TIME_IN IS NOT NULL AND A.TIME_OUT IS NOT NULL ";
                        
                        // 1. 부서 조건
                        if(dept != null && !dept.equals("ALL")) {
                            sql += "AND E.DEPARTMENT = ? ";
                        }
                        
                        // 2. 시작 날짜 조건 (오라클 TO_DATE 사용)
                        if(startDate != null && !startDate.equals("")) {
                            sql += "AND A.WORK_DATE >= TO_DATE(?, 'YYYY-MM-DD') ";
                        }
                        
                        // 3. 종료 날짜 조건
                        if(endDate != null && !endDate.equals("")) {
                            sql += "AND A.WORK_DATE <= TO_DATE(?, 'YYYY-MM-DD') ";
                        }
                        
                        sql += "GROUP BY E.EMPLOYEE_ID, E.NAME, E.DEPARTMENT " +
                               "HAVING ROUND(SUM((A.TIME_OUT - A.TIME_IN) * 24), 1) >= ? " +
                               "ORDER BY TOTAL DESC";

                        pstmt = conn.prepareStatement(sql);
                        
                        // [물음표(?) 채우기] - 순서가 중요합니다!
                        int paramIndex = 1;
                        
                        if(dept != null && !dept.equals("ALL")) {
                            pstmt.setString(paramIndex++, dept);
                        }
                        if(startDate != null && !startDate.equals("")) {
                            pstmt.setString(paramIndex++, startDate);
                        }
                        if(endDate != null && !endDate.equals("")) {
                            pstmt.setString(paramIndex++, endDate);
                        }
                        
                        pstmt.setInt(paramIndex, minHours); // HAVING절의 최소시간

                        rs = pstmt.executeQuery();
                        
                        boolean hasData = false;
                        while(rs.next()) {
                            hasData = true;
                            double total = rs.getDouble("TOTAL");
                %>
                    <tr>
                        <td>
                            <div class="emp-name"><%= rs.getString("NAME") %></div>
                            <div class="emp-dept"><%= rs.getString("DEPARTMENT") %></div>
                        </td>
                        <td style="text-align: right;">
                            <span class="work-time"><%= total %>H</span>
                        </td>
                        <td style="text-align: right;">
                            <% if(total >= 160) { %> 
                                <span class="badge" style="background:#e8f3ff; color:#3182f6;">초과근무</span>
                            <% } else { %>
                                <span class="badge" style="background:#f2f4f6; color:#4e5968;">정상</span>
                            <% } %>
                        </td>
                    </tr>
                <%
                        }
                        if(!hasData) {
                            out.println("<tr><td colspan='3' style='text-align:center; padding:30px; color:#8b95a1;'>조건에 맞는 데이터가 없습니다.</td></tr>");
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                    finally {
                        if(rs!=null) rs.close();
                        if(pstmt!=null) pstmt.close();
                        if(conn!=null) conn.close();
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>