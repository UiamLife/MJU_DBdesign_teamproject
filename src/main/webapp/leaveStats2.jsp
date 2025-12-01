<%@ page contentType="text/html; charset=utf-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.Calendar" %>

<%
    request.setCharacterEncoding("utf-8");
    
    // 현재 연도 (메인 리스트 조회용)
    Calendar cal = Calendar.getInstance();
    int currentYear = cal.get(Calendar.YEAR);
    
    // 검색 및 필터 파라미터
    String dept = request.getParameter("dept");
    String keyword = request.getParameter("keyword");
    String sortOrder = request.getParameter("sortOrder");
    
    // Drill-down 상태 관리를 위한 파라미터
    String selectedEmpId = request.getParameter("selectedEmpId");
    String selectedEmpName = request.getParameter("selectedEmpName");
    String selectedYear = request.getParameter("selectedYear"); 
%>

<!DOCTYPE html>
<html>
<head>
    <title>연차 사용 내역</title>
    <style>
        /* Toss Style CSS */
        body { margin: 0; padding: 0; background-color: #f2f4f6; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; color: #191f28; }
        .container { max-width: 900px; margin: 40px auto; padding: 0 20px; }
        .card { background: white; border-radius: 24px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.03); margin-bottom: 20px; }
        h2 { font-size: 24px; font-weight: 700; margin-bottom: 20px; }
        
        /* Filter Section */
        .filter-box { display: flex; flex-direction: column; gap: 20px; }
        .radio-group { display: flex; gap: 10px; flex-wrap: wrap; }
        .radio-label {
            cursor: pointer; padding: 10px 18px; border-radius: 12px; background-color: #f2f4f6; 
            color: #4e5968; font-weight: 600; font-size: 15px; transition: 0.2s;
        }
        input[type="radio"] { display: none; }
        input[type="radio"]:checked + .radio-label { background-color: #3182f6; color: white; }
        
        .input-row { display: flex; gap: 15px; align-items: center; flex-wrap: wrap; }
        
        input[type="text"], select {
            padding: 12px; border-radius: 12px; border: 1px solid #d1d6db; font-size: 15px; outline: none;
        }
        input[type="text"] { width: 200px; }
        select { cursor: pointer; min-width: 160px; }

        input:focus, select:focus { border-color: #3182f6; box-shadow: 0 0 0 2px rgba(49, 130, 246, 0.1); }
        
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
        .stat-val { font-weight: 600; font-size: 16px; }
        .stat-remain { color: #3182f6; } 

        /* Clickable Row */
        tr.clickable-row { cursor: pointer; transition: background 0.2s; }
        tr.clickable-row:hover { background-color: #f9fafb; }

        /* Modal Style */
        .modal-overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0, 0, 0, 0.5); z-index: 1000;
            display: flex; justify-content: center; align-items: center;
        }
        .modal-card {
            background: white; width: 700px; max-height: 85vh; overflow-y: auto;
            border-radius: 24px; padding: 30px; box-shadow: 0 10px 25px rgba(0,0,0,0.1);
            display: flex; flex-direction: column;
        }
        .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; padding-bottom: 15px; border-bottom: 1px solid #f2f4f6; }
        .modal-title { font-size: 20px; font-weight: 700; }
        .header-left { display: flex; align-items: center; gap: 10px; }
        
        .close-btn { background: none; border: none; font-size: 24px; cursor: pointer; color: #8b95a1; }
        .back-btn { 
            background: #f2f4f6; border: none; padding: 8px 12px; border-radius: 8px; 
            font-size: 14px; font-weight: 600; cursor: pointer; color: #4e5968; 
        }
        .back-btn:hover { background: #e5e8eb; }

        .detail-table th { background-color: #f9fafb; font-size: 14px; text-align: center; }
        .detail-table td { font-size: 14px; text-align: center; padding: 12px; }
        .type-badge { padding: 4px 8px; border-radius: 6px; font-size: 12px; font-weight: bold; background: #f2f4f6; color: #555; }
        .year-badge { background: #3182f6; color: white; padding: 4px 8px; border-radius: 6px; font-weight: bold; font-size: 13px;}
    </style>
    <script>
        function openEmpHistory(empId, empName) {
            var urlParams = new URLSearchParams(window.location.search);
            urlParams.set('selectedEmpId', empId);
            urlParams.set('selectedEmpName', encodeURIComponent(empName));
            urlParams.delete('selectedYear');
            window.location.search = urlParams.toString();
        }

        function openYearDetail(year) {
            var urlParams = new URLSearchParams(window.location.search);
            urlParams.set('selectedYear', year);
            window.location.search = urlParams.toString();
        }

        function goBackToHistory() {
            var urlParams = new URLSearchParams(window.location.search);
            urlParams.delete('selectedYear');
            window.location.search = urlParams.toString();
        }

        function closeModal() {
            var urlParams = new URLSearchParams(window.location.search);
            urlParams.delete('selectedEmpId');
            urlParams.delete('selectedEmpName');
            urlParams.delete('selectedYear');
            window.location.search = urlParams.toString();
        }
    </script>
</head>
<body>
    <div class="container">
        <div class="card">
            <h2>📅 직원 연차 현황</h2>
            <form method="get">
                <div class="filter-box">
                    <div class="radio-group">
                        <label>
                            <input type="radio" name="dept" value="ALL" <%= "ALL".equals(dept) || dept == null ? "checked" : "" %>>
                            <span class="radio-label">전체</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="MANAGEMENT" <%= "MANAGEMENT".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">경영관리</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="MARKETING" <%= "MARKETING".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">마케팅</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="RESEARCH" <%= "RESEARCH".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">연구소</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="DEVELOPMENT" <%= "DEVELOPMENT".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">개발팀</span>
                        </label>
                    </div>

                    <div class="input-row">
                        <span style="font-weight:600; color:#4e5968;">정렬</span>
                        <select name="sortOrder">
                            <option value="">기본 (부서순)</option>
                            <option value="remainDesc" <%= "remainDesc".equals(sortOrder) ? "selected" : "" %>>남은 연차 많은 순</option>
                            <option value="remainAsc" <%= "remainAsc".equals(sortOrder) ? "selected" : "" %>>남은 연차 적은 순</option>
                            <option value="usedDesc" <%= "usedDesc".equals(sortOrder) ? "selected" : "" %>>많이 사용한 순</option>
                            <option value="totalDesc" <%= "totalDesc".equals(sortOrder) ? "selected" : "" %>>총 연차 많은 순</option>
                        </select>

                        <span style="font-weight:600; color:#4e5968; margin-left:10px;">이름</span>
                        <input type="text" name="keyword" value="<%= keyword != null ? keyword : "" %>" placeholder="직원명 입력">
                        
                        <button type="submit" class="search-btn">조회</button>
                    </div>
                </div>
            </form>
        </div>

        <div class="card">
            <table>
                <thead>
                    <tr>
                        <th width="40%">직원 정보</th>
                        <th width="20%" style="text-align: right;">총 연차</th>
                        <th width="20%" style="text-align: right;">사용</th>
                        <th width="20%" style="text-align: right;">현재 잔여</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection conn = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;
                    try {
                        Class.forName("oracle.jdbc.driver.OracleDriver");
                        conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

                        String sql = "SELECT E.EMPLOYEE_ID, E.NAME, E.DEPARTMENT, " +
                                     "       NVL(EL.TOTAL_DAYS, 0) AS TOTAL, " +
                                     "       NVL(EL.USED_DAYS, 0) AS USED, " +
                                     "       (NVL(EL.TOTAL_DAYS, 0) - NVL(EL.USED_DAYS, 0)) AS REMAIN " +
                                     "FROM EMPLOYEE E " +
                                     "LEFT JOIN EMPLOYEE_LEAVE EL ON E.EMPLOYEE_ID = EL.EMPLOYEE_ID AND EL.YEAR = ? " +
                                     "WHERE 1=1 ";
                        
                        if (dept != null && !dept.equals("ALL")) { sql += "AND E.DEPARTMENT = ? "; }
                        if (keyword != null && !keyword.isEmpty()) { sql += "AND E.NAME LIKE ? "; }
                        
                        String orderByClause = "ORDER BY E.DEPARTMENT, E.NAME";
                        if ("remainDesc".equals(sortOrder)) {
                            orderByClause = "ORDER BY (NVL(EL.TOTAL_DAYS, 0) - NVL(EL.USED_DAYS, 0)) DESC, E.NAME";
                        } else if ("remainAsc".equals(sortOrder)) {
                            orderByClause = "ORDER BY (NVL(EL.TOTAL_DAYS, 0) - NVL(EL.USED_DAYS, 0)) ASC, E.NAME";
                        } else if ("usedDesc".equals(sortOrder)) {
                            orderByClause = "ORDER BY NVL(EL.USED_DAYS, 0) DESC, E.NAME";
                        } else if ("totalDesc".equals(sortOrder)) {
                            orderByClause = "ORDER BY NVL(EL.TOTAL_DAYS, 0) DESC, E.NAME";
                        }
                        
                        sql += orderByClause;
                        
                        pstmt = conn.prepareStatement(sql);
                        
                        int idx = 1;
                        pstmt.setInt(idx++, currentYear);
                        if (dept != null && !dept.equals("ALL")) { pstmt.setString(idx++, dept); }
                        if (keyword != null && !keyword.isEmpty()) { pstmt.setString(idx++, "%" + keyword + "%"); }
                        
                        rs = pstmt.executeQuery();
                        boolean hasData = false;
                        
                        while(rs.next()) {
                            hasData = true;
                            String empId = rs.getString("EMPLOYEE_ID");
                            String empName = rs.getString("NAME");
                %>
                    <tr class="clickable-row" onclick="openEmpHistory('<%= empId %>', '<%= empName %>')">
                        <td>
                            <div class="emp-name"><%= empName %></div>
                            <div class="emp-dept" style="color:#8b95a1; font-size:13px;"><%= rs.getString("DEPARTMENT") != null ? rs.getString("DEPARTMENT") : "-" %></div>
                        </td>
                        <td style="text-align: right;"><%= rs.getDouble("TOTAL") %></td>
                        <td style="text-align: right; color:#e93e3e;"><%= rs.getDouble("USED") %></td>
                        <td style="text-align: right;">
                            <span class="stat-val stat-remain"><%= rs.getDouble("REMAIN") %>일</span>
                        </td>
                    </tr>
                <%
                        }
                        if(!hasData) {
                            out.println("<tr><td colspan='4' style='text-align:center; padding:30px; color:#8b95a1;'>데이터가 없습니다.</td></tr>");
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

    <% if(selectedEmpId != null) { 
        boolean isYearDetail = (selectedYear != null && !selectedYear.isEmpty());
    %>
    <div class="modal-overlay" onclick="if(event.target === this) closeModal()">
        <div class="modal-card">
            
            <div class="modal-header">
                <div class="header-left">
                    <% if(isYearDetail) { %>
                        <button class="back-btn" onclick="goBackToHistory()">← 뒤로</button>
                        <div class="modal-title"><%= selectedYear %>년 상세 내역</div>
                    <% } else { %>
                        <div class="modal-title"><%= java.net.URLDecoder.decode(selectedEmpName, "UTF-8") %>님의 연차 이력</div>
                    <% } %>
                </div>
                <button class="close-btn" onclick="closeModal()">×</button>
            </div>
            
            <% if(!isYearDetail) { %>
            <table class="detail-table">
                <thead>
                    <tr>
                        <th width="20%">기준 연도</th>
                        <th width="25%">총 연차</th>
                        <th width="25%">사용 연차</th>
                        <th width="30%">잔여 연차</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection connH = null;
                    PreparedStatement pstmtH = null;
                    ResultSet rsH = null;
                    try {
                        Class.forName("oracle.jdbc.driver.OracleDriver");
                        connH = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

                        String hSql = "SELECT YEAR, TOTAL_DAYS, USED_DAYS, (TOTAL_DAYS - USED_DAYS) AS REMAIN " +
                                      "FROM EMPLOYEE_LEAVE " +
                                      "WHERE EMPLOYEE_ID = ? " +
                                      "ORDER BY YEAR DESC";
                        
                        pstmtH = connH.prepareStatement(hSql);
                        pstmtH.setString(1, selectedEmpId);
                        rsH = pstmtH.executeQuery();
                        
                        boolean hasHist = false;
                        while(rsH.next()) {
                            hasHist = true;
                            String y = rsH.getString("YEAR");
                %>
                        <tr class="clickable-row" onclick="openYearDetail('<%= y %>')">
                            <td><span class="year-badge"><%= y %>년</span></td>
                            <td><%= rsH.getDouble("TOTAL_DAYS") %>일</td>
                            <td style="color:#e93e3e; font-weight:bold;"><%= rsH.getDouble("USED_DAYS") %>일</td>
                            <td style="color:#3182f6; font-weight:bold;"><%= rsH.getDouble("REMAIN") %>일</td>
                        </tr>
                <%
                        }
                        if(!hasHist) {
                            out.println("<tr><td colspan='4' style='padding:20px; color:#8b95a1;'>연차 생성 기록이 없습니다.</td></tr>");
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                    finally {
                        if(rsH!=null) rsH.close();
                        if(pstmtH!=null) pstmtH.close();
                        if(connH!=null) connH.close();
                    }
                %>
                </tbody>
            </table>
            <div style="margin-top:15px; font-size:13px; color:#8b95a1; text-align:center;">
                * 연도 항목을 클릭하면 상세 내역을 볼 수 있습니다.
            </div>

            <% } else { 
                // [LEVEL 3] 상세 내역 - 차감일수 계산 로직 수정 (DEDUCT_DAYS * 기간)
            %>
            <table class="detail-table">
                <thead>
                    <tr>
                        <th width="25%">기간</th>
                        <th width="15%">유형</th>
                        <th width="15%">차감</th>
                        <th width="45%">사유</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection connD = null;
                    PreparedStatement pstmtD = null;
                    ResultSet rsD = null;
                    try {
                        Class.forName("oracle.jdbc.driver.OracleDriver");
                        connD = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

                        // [수정] 차감일수를 '단가(DEDUCT_DAYS)'가 아닌 '기간 * 단가'로 계산
                        // (종료일 - 시작일 + 1) * 타입별차감일
                        // NVL(L.END_DATE, L.START_DATE) 처리는 당일 연차일 경우를 대비
                        String dSql = "SELECT TO_CHAR(L.START_DATE, 'YYYY-MM-DD') AS S_DATE, " +
                                      "       TO_CHAR(L.END_DATE, 'YYYY-MM-DD') AS E_DATE, " +
                                      "       LT.TYPE_NAME, " +
                                      "       ((TRUNC(NVL(L.END_DATE, L.START_DATE)) - TRUNC(L.START_DATE) + 1) * LT.DEDUCT_DAYS) AS REAL_DEDUCT, " +
                                      "       L.REASON " +
                                      "FROM LEAVE L " +
                                      "JOIN LEAVE_TYPE LT ON L.LEAVE_TYPE_ID = LT.LEAVE_TYPE_ID " +
                                      "WHERE L.EMPLOYEE_ID = ? " +
                                      "AND TO_CHAR(L.START_DATE, 'YYYY') = ? " +
                                      "ORDER BY L.START_DATE ASC"; 
                        
                        pstmtD = connD.prepareStatement(dSql);
                        pstmtD.setString(1, selectedEmpId);
                        pstmtD.setString(2, selectedYear);
                        rsD = pstmtD.executeQuery();
                        
                        boolean hasDetail = false;
                        while(rsD.next()) {
                            hasDetail = true;
                            String period = rsD.getString("S_DATE");
                            String eDate = rsD.getString("E_DATE");
                            if(eDate != null && !eDate.equals(period)) {
                                period += " ~<br>" + eDate;
                            }
                %>
                        <tr>
                            <td><%= period %></td>
                            <td><span class="type-badge"><%= rsD.getString("TYPE_NAME") %></span></td>
                            <td><%= rsD.getDouble("REAL_DEDUCT") %>일</td>
                            <td style="text-align:left; color:#555;"><%= rsD.getString("REASON") %></td>
                        </tr>
                <%
                        }
                        if(!hasDetail) {
                            out.println("<tr><td colspan='4' style='padding:20px; color:#8b95a1;'>" + selectedYear + "년에는 사용 내역이 없습니다.</td></tr>");
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                    finally {
                        if(rsD!=null) rsD.close();
                        if(pstmtD!=null) pstmtD.close();
                        if(connD!=null) connD.close();
                    }
                %>
                </tbody>
            </table>
            <% } %>

        </div>
    </div>
    <% } %>

</body>
</html>