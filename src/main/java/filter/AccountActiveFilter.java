package filter;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;

import model.MemberDAO;
import model.MemberDTO;

/**
 * Filter to ensure that if a user's account has been deactivated (is_active = 'N'),
 * any existing session is invalidated and the user is redirected to login.
 * Excludes static resources and public endpoints like login/register.
 */
@WebFilter("/*")
public class AccountActiveFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // no init
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (!(request instanceof HttpServletRequest) || !(response instanceof HttpServletResponse)) {
            chain.doFilter(request, response);
            return;
        }

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String contextPath = req.getContextPath();
        String uri = req.getRequestURI();
        String path = uri.substring(contextPath.length());

        // Skip static resources and certain public endpoints
        if (path.startsWith("/css/") || path.startsWith("/js/") || path.startsWith("/images/") ||
            path.startsWith("/img/") || path.startsWith("/fonts/") || path.startsWith("/webjars/") ||
            path.endsWith(".css") || path.endsWith(".js") || path.endsWith(".png") || path.endsWith(".jpg") ||
            path.endsWith(".jpeg") || path.endsWith(".gif") || path.endsWith(".svg") || path.endsWith(".woff") ||
            path.endsWith(".woff2") || path.endsWith(".map") || path.startsWith("/login.jsp") ||
            path.startsWith("/login_process.jsp") || path.startsWith("/register.jsp") || path.startsWith("/register_process.jsp") ||
            path.startsWith("/logout_process.jsp")) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(false);
        if (session != null) {
            Object uidObj = session.getAttribute("userId");
            if (uidObj != null) {
                String userId = uidObj.toString();
                try {
                    MemberDAO dao = new MemberDAO();
                    MemberDTO member = dao.getUserInfo(userId);
                    if (member != null) {
                        String isActive = member.getIsActive();
                        if (isActive != null && isActive.equalsIgnoreCase("N")) {
                            // invalidate session and redirect to login
                            session.invalidate();
                            res.sendRedirect(req.getContextPath() + "/login.jsp?error=account_disabled");
                            return;
                        }
                    }
                } catch (Exception e) {
                    // If DB check fails, allow the request to proceed (fail open) but log
                    e.printStackTrace();
                }
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // no destroy
    }
}
