"""
3D Concept Visualizer - Educational STEM Application
A modular, object-oriented application for visualizing mathematical and physical concepts
Author: Enhanced by CS Professor
"""

import tkinter as tk
from tkinter import messagebox, ttk
import math
from typing import Dict, List, Optional
from dataclasses import dataclass
from enum import Enum


# ===================== Data Structures =====================

class ConceptCategory(Enum):
    """Enumeration for concept categories"""
    MATHEMATICS = "Math"
    PHYSICS = "Physics"
    ENGINEERING = "Engineering"


@dataclass
class Concept:
    """Data class representing a visualizable concept"""
    id: str
    name: str
    category: ConceptCategory
    color: str
    icon: str
    description: str


@dataclass
class UserCredentials:
    """Data class for user authentication"""
    email: str
    password: str
    name: Optional[str] = None
    
    def is_valid_login(self) -> bool:
        return bool(self.email and self.password)
    
    def is_valid_signup(self) -> bool:
        return bool(self.name and self.email and self.password)


# ===================== Validation Module =====================

class InputValidator:
    """Handles input validation with security best practices"""
    
    @staticmethod
    def validate_email(email: str) -> bool:
        """Validate email format"""
        if not email or len(email) < 5:
            return False
        return '@' in email and '.' in email.split('@')[-1]
    
    @staticmethod
    def validate_password(password: str) -> bool:
        """Validate password strength"""
        return len(password) >= 6
    
    @staticmethod
    def validate_name(name: str) -> bool:
        """Validate name format"""
        return len(name.strip()) >= 2


# ===================== Animation Engine =====================

class AnimationEngine:
    """Handles all animation calculations and rendering logic"""
    
    @staticmethod
    def draw_matrix_transformation(canvas: tk.Canvas, cx: float, cy: float, t: float) -> None:
        """Renders matrix transformation visualization"""
        scale = math.sin(t) * 0.5 + 1.5
        rotation = t * 0.5
        
        for i in range(-3, 4):
            for j in range(-3, 4):
                x, y = i * 40, j * 40
                rx = (x * math.cos(rotation) - y * math.sin(rotation)) * scale + cx
                ry = (x * math.sin(rotation) + y * math.cos(rotation)) * scale + cy
                canvas.create_oval(rx-3, ry-3, rx+3, ry+3, fill="#8b5cf6", outline="")
        
        vec1_x = 80 * math.cos(rotation) * scale + cx
        vec1_y = 80 * math.sin(rotation) * scale + cy
        canvas.create_line(cx, cy, vec1_x, vec1_y, fill="#a78bfa", width=3, arrow=tk.LAST)
        
        vec2_x = -80 * math.sin(rotation) * scale + cx
        vec2_y = 80 * math.cos(rotation) * scale + cy
        canvas.create_line(cx, cy, vec2_x, vec2_y, fill="#a78bfa", width=3, arrow=tk.LAST)
        
        canvas.create_text(50, 40, text="[cos θ  -sin θ]", fill="#8b5cf6", 
                          font=("Courier", 12, "bold"), anchor="w")
        canvas.create_text(50, 60, text="[sin θ   cos θ]", fill="#8b5cf6", 
                          font=("Courier", 12, "bold"), anchor="w")
    
    @staticmethod
    def draw_pendulum(canvas: tk.Canvas, cx: float, cy: float, t: float, length: float = 150) -> None:
        """Renders simple harmonic motion of pendulum"""
        amplitude = 0.6
        angular_frequency = 2.0
        angle = amplitude * math.sin(angular_frequency * t)
        
        bob_x = cx + math.sin(angle) * length
        bob_y = cy + math.cos(angle) * length
        
        canvas.create_oval(cx-8, cy-8, cx+8, cy+8, fill="#94a3b8", outline="")
        canvas.create_line(cx, cy, bob_x, bob_y, fill="#64748b", width=3)
        canvas.create_oval(bob_x-20, bob_y-20, bob_x+20, bob_y+20, 
                          fill="#ec4899", outline="#be185d", width=3)
        
        start_angle = 90 - math.degrees(amplitude)
        extent = math.degrees(2 * amplitude)
        canvas.create_arc(cx-length, cy-length, cx+length, cy+length,
                         start=start_angle, extent=extent,
                         outline="#ec4899", width=2, style=tk.ARC, dash=(3, 3))
        
        canvas.create_text(cx, cy + length + 40, text=f"Length: {length:.0f}px", 
                          fill="#cbd5e1", font=("Arial", 11, "bold"))
    
    @staticmethod
    def draw_wave(canvas: tk.Canvas, cx: float, cy: float, width: int, t: float, amplitude: float = 50) -> None:
        """Renders wave propagation with interference patterns"""
        wave_number = 0.02
        angular_frequency = 3.0
        
        for phase_offset in range(3):
            points = []
            for x in range(0, width, 3):
                y = cy + amplitude * math.cos(phase_offset * 0.3) * math.sin(wave_number * (x - cx) - 
                                              angular_frequency * t + phase_offset * 0.5)
                points.extend([x, y])
            
            if len(points) >= 4:
                canvas.create_line(points, fill="#06b6d4", width=2 + phase_offset, smooth=True)
        
        wavelength = (2 * math.pi) / wave_number
        indicator_y = cy - 80
        canvas.create_line(cx, indicator_y, cx + wavelength, indicator_y,
                          fill="#22d3ee", width=2, arrow=tk.BOTH)
        canvas.create_text(cx + wavelength/2, indicator_y - 15, 
                          text="λ (wavelength)", fill="#06b6d4", font=("Arial", 10, "bold"))
        
        canvas.create_text(cx, cy + 100, text=f"Amplitude: {amplitude:.0f}", 
                          fill="#cbd5e1", font=("Arial", 11, "bold"))
    
    @staticmethod
    def draw_atomic_structure(canvas: tk.Canvas, cx: float, cy: float, t: float) -> None:
        """Renders Bohr model atomic structure"""
        canvas.create_oval(cx-15, cy-15, cx+15, cy+15, fill="#f59e0b", 
                          outline="#d97706", width=3)
        canvas.create_text(cx, cy, text="N", fill="white", font=("Arial", 10, "bold"))
        
        orbit_radii = [60, 100, 140]
        for shell_index, radius in enumerate(orbit_radii):
            orbit_angle = shell_index * math.pi / 3
            
            for angle_deg in range(0, 360, 4):
                rad = math.radians(angle_deg)
                x = math.cos(rad) * radius
                y = math.sin(rad) * radius * 0.3
                rx = x * math.cos(orbit_angle) - y * math.sin(orbit_angle) + cx
                ry = x * math.sin(orbit_angle) + y * math.cos(orbit_angle) + cy
                canvas.create_oval(rx-1, ry-1, rx+1, ry+1, fill="#f59e0b", outline="")
            
            electron_velocity = 1.0 + shell_index * 0.5
            electron_angle = electron_velocity * t
            ex = math.cos(electron_angle) * radius
            ey = math.sin(electron_angle) * radius * 0.3
            erx = ex * math.cos(orbit_angle) - ey * math.sin(orbit_angle) + cx
            ery = ex * math.sin(orbit_angle) + ey * math.cos(orbit_angle) + cy
            
            canvas.create_oval(erx-7, ery-7, erx+7, ery+7,
                              fill="#3b82f6", outline="#1d4ed8", width=2)
            canvas.create_text(erx, ery, text="e⁻", fill="white", font=("Arial", 7, "bold"))
    
    @staticmethod
    def draw_circuit_simulation(canvas: tk.Canvas, cx: float, cy: float, t: float, voltage: float = 5.0) -> None:
        """Renders a simple RC circuit simulation"""
        canvas.create_rectangle(cx-20, cy-30, cx+20, cy+30, fill="#10b981", outline="#059669", width=2)
        canvas.create_text(cx, cy, text=f"{voltage:.1f}V", fill="white", font=("Arial", 10, "bold"))
        
        res_x = cx + 80
        cap_x = cx + 160
        canvas.create_rectangle(res_x-15, cy-10, res_x+15, cy+10, fill="#ef4444", outline="#dc2626", width=2)
        canvas.create_text(res_x, cy, text="R", fill="white", font=("Arial", 10, "bold"))
        
        canvas.create_line(cap_x-15, cy-15, cap_x-15, cy+15, fill="#f59e0b", width=3)
        canvas.create_line(cap_x+15, cy-15, cap_x+15, cy+15, fill="#f59e0b", width=3)
        canvas.create_text(cap_x, cy, text="C", fill="#1e293b", font=("Arial", 10, "bold"))
        
        canvas.create_line(cx+20, cy, res_x-15, cy, fill="#64748b", width=3)
        canvas.create_line(res_x+15, cy, cap_x-15, cy, fill="#64748b", width=3)
        
        current_pos = (t * 100) % 200 + cx + 20
        if cx + 20 <= current_pos <= cap_x - 15:
            canvas.create_oval(current_pos-5, cy-5, current_pos+5, cy+5, fill="#06b6d4", outline="")
        
        canvas.create_text(cx + 90, cy - 50, text=f"V_drop: {voltage * 0.7:.1f}V", 
                          fill="#06b6d4", font=("Arial", 10, "bold"))
        canvas.create_text(cx + 90, cy + 60, text=f"Input: {voltage:.1f}V", 
                          fill="#cbd5e1", font=("Arial", 11, "bold"))
    
    @staticmethod
    def draw_beam_deflection(canvas: tk.Canvas, cx: float, cy: float, t: float, load: float = 100) -> None:
        """Renders beam deflection under load"""
        beam_length = 300
        deflection = load * 0.01 * math.sin(t * 2)
        
        canvas.create_rectangle(cx - beam_length/2 - 10, cy + 50, cx - beam_length/2 + 10, cy + 70, fill="#64748b")
        canvas.create_rectangle(cx + beam_length/2 - 10, cy + 50, cx + beam_length/2 + 10, cy + 70, fill="#64748b")
        
        points = []
        for x in range(int(cx - beam_length/2), int(cx + beam_length/2), 10):
            y_offset = deflection * math.sin((x - (cx - beam_length/2)) / beam_length * math.pi)
            points.extend([x, cy + y_offset])
        
        if len(points) >= 4:
            canvas.create_line(points, fill="#8b5cf6", width=5, smooth=True)
        
        load_x = cx
        load_y = cy - 60
        canvas.create_line(load_x, load_y, load_x, cy - 10, fill="#ef4444", width=3, arrow=tk.LAST)
        canvas.create_text(load_x, load_y - 15, text=f"Load: {load:.0f}N", fill="#ef4444", font=("Arial", 10, "bold"))
        
        canvas.create_text(cx, cy + 95, text=f"Deflection: {abs(deflection):.2f} mm", 
                          fill="#8b5cf6", font=("Arial", 11, "bold"))
    
    @staticmethod
    def draw_heat_transfer(canvas: tk.Canvas, cx: float, cy: float, t: float, temp_diff: float = 50) -> None:
        """Renders heat conduction through a rod"""
        rod_length = 400
        rod_height = 20
        
        canvas.create_rectangle(cx - rod_length/2, cy - rod_height/2, cx + rod_length/2, cy + rod_height/2, 
                               fill="#f59e0b", outline="#d97706", width=2)
        
        for x in range(int(cx - rod_length/2), int(cx + rod_length/2), 10):
            temp = temp_diff * (1 - (x - (cx - rod_length/2)) / rod_length)
            color_intensity = max(0, min(255, int(255 * (temp / temp_diff))))
            color = f"#{color_intensity:02x}{int(0.5*color_intensity):02x}00"
            canvas.create_rectangle(x-5, cy - rod_height/2, x+5, cy + rod_height/2, fill=color, outline="")
        
        for i in range(5):
            arrow_x = cx - rod_length/2 + 20 + i * (rod_length / 6)
            canvas.create_line(arrow_x, cy, arrow_x + 25, cy, fill="#ef4444", width=2, arrow=tk.LAST)
        
        canvas.create_text(cx - rod_length/2 - 60, cy, text=f"Hot: {temp_diff:.0f}°C", 
                          fill="#ef4444", font=("Arial", 10, "bold"))
        canvas.create_text(cx + rod_length/2 + 60, cy, text="Cold: 0°C", 
                          fill="#06b6d4", font=("Arial", 10, "bold"))
        
        canvas.create_text(cx, cy + 50, text=f"ΔT = {temp_diff:.0f}°C", 
                          fill="#cbd5e1", font=("Arial", 11, "bold"))


# ===================== UI Theme =====================

class ThemeColors:
    """Centralized color scheme"""
    BACKGROUND_DARK = "#0f172a"
    BACKGROUND_MEDIUM = "#1e293b"
    BACKGROUND_LIGHT = "#334155"
    PRIMARY = "#8b5cf6"
    TEXT_PRIMARY = "white"
    TEXT_SECONDARY = "#cbd5e1"
    TEXT_MUTED = "#94a3b8"


# ===================== Main Application =====================

class ConceptVisualizerApp:
    """Main application implementing MVC architecture"""
    
    def __init__(self, root: tk.Tk):
        self.root = root
        self._configure_window()
        self._initialize_state()
        self._load_concepts()
        self.show_login_screen()
    
    def _configure_window(self) -> None:
        self.root.title("3D Concept Visualizer - STEM Education Platform")
        self.root.geometry("1200x800")
        self.root.configure(bg=ThemeColors.BACKGROUND_DARK)
        self.root.minsize(800, 600)
    
    def _initialize_state(self) -> None:
        self.is_authenticated = False
        self.show_login_form = True
        self.selected_concept: Optional[Concept] = None
        self.animation_active = False
        self.animation_time = 0.0
        self.animation_id: Optional[str] = None
        self.animation_speed_var = tk.DoubleVar(value=1.0)
        
        self.login_email_var = tk.StringVar()
        self.login_password_var = tk.StringVar()
        self.signup_name_var = tk.StringVar()
        self.signup_email_var = tk.StringVar()
        self.signup_password_var = tk.StringVar()
        
        self.pendulum_length = tk.DoubleVar(value=150)
        self.wave_amplitude = tk.DoubleVar(value=50)
        self.circuit_voltage = tk.DoubleVar(value=5.0)
        self.beam_load = tk.DoubleVar(value=100)
        self.heat_temp_diff = tk.DoubleVar(value=50)
    
    def _load_concepts(self) -> None:
        self.concepts: List[Concept] = [
            Concept("matrix", "Matrix Transformations", ConceptCategory.MATHEMATICS,
                   "#8b5cf6", "🔢", "Visualize 2D rotation matrices [cos θ, -sin θ; sin θ, cos θ]."),
            Concept("pendulum", "Simple Pendulum", ConceptCategory.PHYSICS,
                   "#ec4899", "⚙", "Observe simple harmonic motion θ(t) = θ₀·sin(ωt)."),
            Concept("wave", "Wave Propagation", ConceptCategory.PHYSICS,
                   "#06b6d4", "〰", "Explore wave motion y(x,t) = A·sin(kx - ωt)."),
            Concept("atomic", "Atomic Structure", ConceptCategory.PHYSICS,
                   "#f59e0b", "⚛", "Visualize Bohr model with quantized electron orbits."),
            Concept("circuit", "RC Circuit", ConceptCategory.ENGINEERING,
                   "#10b981", "⚡", "Simulate voltage and current in a resistor-capacitor circuit."),
            Concept("beam", "Beam Deflection", ConceptCategory.ENGINEERING,
                   "#8b5cf6", "🏗", "Visualize structural deflection under applied load."),
            Concept("heat", "Heat Conduction", ConceptCategory.ENGINEERING,
                   "#ef4444", "🔥", "Observe temperature gradient in conductive heat transfer.")
        ]
        self.concept_map: Dict[str, Concept] = {c.id: c for c in self.concepts}
    
    def clear_window(self) -> None:
        for widget in self.root.winfo_children():
            widget.destroy()
    
    # ==================== Authentication UI ====================
    
    def show_login_screen(self) -> None:
        self.clear_window()
        main_container = tk.Frame(self.root, bg=ThemeColors.BACKGROUND_DARK)
        main_container.pack(expand=True)
        
        auth_card = tk.Frame(main_container, bg=ThemeColors.BACKGROUND_MEDIUM, relief=tk.RAISED, bd=3)
        auth_card.pack(padx=50, pady=50)
        
        title = tk.Label(auth_card, text="⚛ Concept Visualizer", font=("Arial", 32, "bold"), 
                        bg=ThemeColors.BACKGROUND_MEDIUM, fg=ThemeColors.TEXT_PRIMARY)
        title.pack(pady=(35, 8))
        
        subtitle = tk.Label(auth_card, text="Interactive STEM Learning Platform", font=("Arial", 13), 
                           bg=ThemeColors.BACKGROUND_MEDIUM, fg=ThemeColors.TEXT_MUTED)
        subtitle.pack(pady=(0, 25))
        
        toggle_frame = tk.Frame(auth_card, bg=ThemeColors.BACKGROUND_MEDIUM)
        toggle_frame.pack(pady=15)
        
        login_btn = tk.Button(toggle_frame, text="Login", font=("Arial", 12, "bold"),
            bg=ThemeColors.PRIMARY if self.show_login_form else ThemeColors.BACKGROUND_LIGHT,
            fg=ThemeColors.TEXT_PRIMARY, width=16, bd=0, pady=10, cursor="hand2",
            command=lambda: self._toggle_auth_form(True))
        login_btn.pack(side=tk.LEFT, padx=5)
        
        signup_btn = tk.Button(toggle_frame, text="Sign Up", font=("Arial", 12, "bold"),
            bg=ThemeColors.PRIMARY if not self.show_login_form else ThemeColors.BACKGROUND_LIGHT,
            fg=ThemeColors.TEXT_PRIMARY, width=16, bd=0, pady=10, cursor="hand2",
            command=lambda: self._toggle_auth_form(False))
        signup_btn.pack(side=tk.LEFT, padx=5)
        
        self.form_container = tk.Frame(auth_card, bg=ThemeColors.BACKGROUND_MEDIUM)
        self.form_container.pack(pady=25, padx=50)
        self._render_auth_form()
    
    def _toggle_auth_form(self, show_login: bool) -> None:
        self.show_login_form = show_login
        self.show_login_screen()
    
    def _render_auth_form(self) -> None:
        if self.show_login_form:
            self._create_input_field(self.form_container, "Email Address", self.login_email_var, False)
            self._create_input_field(self.form_container, "Password", self.login_password_var, True)
            tk.Button(self.form_container, text="Login to Dashboard", 
                font=("Arial", 12, "bold"), bg=ThemeColors.PRIMARY, fg=ThemeColors.TEXT_PRIMARY, 
                width=35, bd=0, pady=12, cursor="hand2", command=self._handle_login).pack(pady=25)
        else:
            self._create_input_field(self.form_container, "Full Name", self.signup_name_var, False)
            self._create_input_field(self.form_container, "Email Address", self.signup_email_var, False)
            self._create_input_field(self.form_container, "Password (min 6 characters)", self.signup_password_var, True)
            tk.Button(self.form_container, text="Create Account", 
                font=("Arial", 12, "bold"), bg=ThemeColors.PRIMARY, fg=ThemeColors.TEXT_PRIMARY, 
                width=35, bd=0, pady=12, cursor="hand2", command=self._handle_signup).pack(pady=25)
    
    def _create_input_field(self, parent: tk.Frame, label: str, variable: tk.StringVar, is_password: bool) -> None:
        tk.Label(parent, text=label, font=("Arial", 10, "bold"), 
                bg=ThemeColors.BACKGROUND_MEDIUM, fg=ThemeColors.TEXT_SECONDARY).pack(anchor="w", pady=(12, 6))
        entry = tk.Entry(parent, textvariable=variable, font=("Arial", 12), width=38, 
            bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_PRIMARY, 
            insertbackground=ThemeColors.TEXT_PRIMARY, bd=2, relief=tk.FLAT, show="●" if is_password else "")
        entry.pack(pady=(0, 8), ipady=10)
    
    def _handle_login(self) -> None:
        credentials = UserCredentials(self.login_email_var.get().strip(), self.login_password_var.get())
        
        if not credentials.is_valid_login():
            messagebox.showwarning("Login Failed", "Please enter both email and password.")
            return
        
        if not InputValidator.validate_email(credentials.email):
            messagebox.showwarning("Invalid Email", "Please enter a valid email address.")
            return
        
        self.is_authenticated = True
        self._clear_form_data()
        self.show_dashboard()
    
    def _handle_signup(self) -> None:
        credentials = UserCredentials(self.signup_email_var.get().strip(),
                                     self.signup_password_var.get(),
                                     self.signup_name_var.get().strip())
        
        if not credentials.is_valid_signup():
            messagebox.showwarning("Signup Failed", "Please fill in all required fields.")
            return
        
        if not InputValidator.validate_name(credentials.name):
            messagebox.showwarning("Invalid Name", "Name must be at least 2 characters.")
            return
        
        if not InputValidator.validate_email(credentials.email):
            messagebox.showwarning("Invalid Email", "Please enter a valid email address.")
            return
        
        if not InputValidator.validate_password(credentials.password):
            messagebox.showwarning("Weak Password", "Password must be at least 6 characters.")
            return
        
        self.is_authenticated = True
        self._clear_form_data()
        messagebox.showinfo("Success", f"Welcome, {credentials.name}!")
        self.show_dashboard()
    
    def _clear_form_data(self) -> None:
        for var in [self.login_email_var, self.login_password_var, self.signup_name_var,
                    self.signup_email_var, self.signup_password_var]:
            var.set("")
    
    # ==================== Dashboard UI ====================
    
    def show_dashboard(self) -> None:
        self.clear_window()
        
        header = tk.Frame(self.root, bg=ThemeColors.BACKGROUND_MEDIUM, height=70)
        header.pack(fill=tk.X)
        header.pack_propagate(False)
        
        tk.Label(header, text="⚛ Concept Visualizer", font=("Arial", 20, "bold"), 
                bg=ThemeColors.BACKGROUND_MEDIUM, fg=ThemeColors.TEXT_PRIMARY).pack(side=tk.LEFT, padx=25, pady=20)
        
        tk.Button(header, text="Logout", font=("Arial", 11, "bold"),
            bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_PRIMARY, bd=0, 
            padx=25, pady=10, cursor="hand2", command=self._handle_logout).pack(side=tk.RIGHT, padx=25, pady=20)
        
        content = tk.Frame(self.root, bg=ThemeColors.BACKGROUND_DARK)
        content.pack(fill=tk.BOTH, expand=True, padx=30, pady=25)
        
        tk.Label(content, text="Explore STEM Concepts in 3D", 
                font=("Arial", 28, "bold"), bg=ThemeColors.BACKGROUND_DARK, 
                fg=ThemeColors.TEXT_PRIMARY).pack(pady=(25, 12))
        
        tk.Label(content, text="Interactive visualizations for mathematics, physics, and engineering", 
                font=("Arial", 14), bg=ThemeColors.BACKGROUND_DARK, 
                fg=ThemeColors.TEXT_MUTED).pack(pady=(0, 30))
        
        grid_frame = tk.Frame(content, bg=ThemeColors.BACKGROUND_DARK)
        grid_frame.pack(pady=25)
        
        for i in range(4):
            grid_frame.columnconfigure(i, weight=1, minsize=250)
        
        for index, concept in enumerate(self.concepts):
            row, col = index // 4, index % 4
            self._create_concept_card(grid_frame, concept, row, col)
    
    def _create_concept_card(self, parent: tk.Frame, concept: Concept, row: int, col: int) -> None:
        card = tk.Frame(parent, bg=ThemeColors.BACKGROUND_MEDIUM, relief=tk.RAISED, bd=2)
        card.grid(row=row, column=col, padx=12, pady=12, sticky="nsew")
        
        tk.Label(card, text=concept.icon, font=("Arial", 48), 
                bg=ThemeColors.BACKGROUND_MEDIUM).pack(pady=(25, 12))
        
        tk.Label(card, text=concept.name, font=("Arial", 13, "bold"), 
                bg=ThemeColors.BACKGROUND_MEDIUM, fg=ThemeColors.TEXT_PRIMARY, 
                wraplength=200).pack(pady=8)
        
        tk.Label(card, text=concept.category.value, font=("Arial", 9, "bold"), 
                bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_SECONDARY, 
                padx=12, pady=5).pack(pady=(8, 25))
        
        tk.Button(card, text="Visualize →", font=("Arial", 11, "bold"),
            bg=concept.color, fg=ThemeColors.TEXT_PRIMARY, bd=0, padx=25, pady=8, 
            cursor="hand2", command=lambda c=concept: self.show_visualization(c)).pack(pady=(0, 20))
    
    def _handle_logout(self) -> None:
        self.is_authenticated = False
        self.selected_concept = None
        self._stop_animation()
        self.show_login_form = True
        self._clear_form_data()
        self.show_login_screen()
    
    # ==================== Visualization UI ====================
    
    def show_visualization(self, concept: Concept) -> None:
        self.selected_concept = concept
        self._stop_animation()
        self.clear_window()
        
        header = tk.Frame(self.root, bg=ThemeColors.BACKGROUND_MEDIUM, height=70)
        header.pack(fill=tk.X)
        header.pack_propagate(False)
        
        tk.Button(header, text="← Back", font=("Arial", 11, "bold"),
            bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_PRIMARY, bd=0, 
            padx=20, pady=10, cursor="hand2", command=self.show_dashboard).pack(side=tk.LEFT, padx=25, pady=20)
        
        tk.Label(header, text=f"{concept.icon} {concept.name}", font=("Arial", 20, "bold"), 
                bg=ThemeColors.BACKGROUND_MEDIUM, fg=ThemeColors.TEXT_PRIMARY).pack(side=tk.LEFT, padx=25, pady=20)
        
        canvas_container = tk.Frame(self.root, bg=ThemeColors.BACKGROUND_DARK)
        canvas_container.pack(fill=tk.BOTH, expand=True, padx=45, pady=25)
        
        self.canvas = tk.Canvas(canvas_container, bg=ThemeColors.BACKGROUND_MEDIUM, 
            highlightthickness=3, highlightbackground=ThemeColors.BACKGROUND_LIGHT)
        self.canvas.pack(fill=tk.BOTH, expand=True)
        
        desc_container = tk.Frame(self.root, bg=ThemeColors.BACKGROUND_MEDIUM)
        desc_container.pack(fill=tk.X, padx=45, pady=(0, 20))
        
        tk.Label(desc_container, text=concept.description, font=("Arial", 12), 
                bg=ThemeColors.BACKGROUND_MEDIUM, fg=ThemeColors.TEXT_SECONDARY,
                wraplength=1100, justify=tk.LEFT).pack(pady=15, padx=35)
        
        control_container = tk.Frame(self.root, bg=ThemeColors.BACKGROUND_LIGHT)
        control_container.pack(fill=tk.X, padx=45, pady=(0, 25))
        
        controls_frame = tk.Frame(control_container, bg=ThemeColors.BACKGROUND_LIGHT)
        controls_frame.pack(pady=15)
        
        speed_frame = tk.Frame(controls_frame, bg=ThemeColors.BACKGROUND_LIGHT)
        speed_frame.pack(side=tk.LEFT, padx=15)
        tk.Label(speed_frame, text="Speed:", font=("Arial", 10, "bold"),
                bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_SECONDARY).pack(side=tk.LEFT, padx=5)
        ttk.Scale(speed_frame, from_=0.1, to=3.0, orient=tk.HORIZONTAL, length=120,
                 variable=self.animation_speed_var).pack(side=tk.LEFT, padx=5)
        
        if concept.id == "pendulum":
            param_frame = tk.Frame(controls_frame, bg=ThemeColors.BACKGROUND_LIGHT)
            param_frame.pack(side=tk.LEFT, padx=15)
            tk.Label(param_frame, text="Length:", font=("Arial", 10, "bold"),
                    bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_SECONDARY).pack(side=tk.LEFT, padx=5)
            ttk.Scale(param_frame, from_=50, to=250, orient=tk.HORIZONTAL, length=120,
                     variable=self.pendulum_length).pack(side=tk.LEFT, padx=5)
        elif concept.id == "wave":
            param_frame = tk.Frame(controls_frame, bg=ThemeColors.BACKGROUND_LIGHT)
            param_frame.pack(side=tk.LEFT, padx=15)
            tk.Label(param_frame, text="Amplitude:", font=("Arial", 10, "bold"),
                    bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_SECONDARY).pack(side=tk.LEFT, padx=5)
            ttk.Scale(param_frame, from_=10, to=100, orient=tk.HORIZONTAL, length=120,
                     variable=self.wave_amplitude).pack(side=tk.LEFT, padx=5)
        elif concept.id == "circuit":
            param_frame = tk.Frame(controls_frame, bg=ThemeColors.BACKGROUND_LIGHT)
            param_frame.pack(side=tk.LEFT, padx=15)
            tk.Label(param_frame, text="Voltage:", font=("Arial", 10, "bold"),
                    bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_SECONDARY).pack(side=tk.LEFT, padx=5)
            ttk.Scale(param_frame, from_=1.0, to=10.0, orient=tk.HORIZONTAL, length=120,
                     variable=self.circuit_voltage).pack(side=tk.LEFT, padx=5)
        elif concept.id == "beam":
            param_frame = tk.Frame(controls_frame, bg=ThemeColors.BACKGROUND_LIGHT)
            param_frame.pack(side=tk.LEFT, padx=15)
            tk.Label(param_frame, text="Load:", font=("Arial", 10, "bold"),
                    bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_SECONDARY).pack(side=tk.LEFT, padx=5)
            ttk.Scale(param_frame, from_=10, to=200, orient=tk.HORIZONTAL, length=120,
                     variable=self.beam_load).pack(side=tk.LEFT, padx=5)
        elif concept.id == "heat":
            param_frame = tk.Frame(controls_frame, bg=ThemeColors.BACKGROUND_LIGHT)
            param_frame.pack(side=tk.LEFT, padx=15)
            tk.Label(param_frame, text="Temp Δ:", font=("Arial", 10, "bold"),
                    bg=ThemeColors.BACKGROUND_LIGHT, fg=ThemeColors.TEXT_SECONDARY).pack(side=tk.LEFT, padx=5)
            ttk.Scale(param_frame, from_=10, to=100, orient=tk.HORIZONTAL, length=120,
                     variable=self.heat_temp_diff).pack(side=tk.LEFT, padx=5)
        
        self.play_pause_btn = tk.Button(controls_frame, text="⏸ Pause", font=("Arial", 10, "bold"),
                                       bg=ThemeColors.PRIMARY, fg=ThemeColors.TEXT_PRIMARY, bd=0,
                                       padx=20, pady=8, cursor="hand2", command=self._toggle_animation)
        self.play_pause_btn.pack(side=tk.LEFT, padx=15)
        
        self.animation_active = True
        self.animation_time = 0.0
        self._animate()
    
    def _toggle_animation(self) -> None:
        if self.animation_active:
            self._stop_animation()
            self.play_pause_btn.config(text="▶ Play")
        else:
            self.animation_active = True
            self._animate()
            self.play_pause_btn.config(text="⏸ Pause")
    
    def _animate(self) -> None:
        """Main animation loop"""
        if not self.animation_active or not self.selected_concept:
            return
        
        self.canvas.delete("all")
        
        width, height = self.canvas.winfo_width(), self.canvas.winfo_height()
        if width < 2 or height < 2:
            self.animation_id = self.root.after(50, self._animate)
            return
        
        cx, cy = width / 2, height / 2
        
        if self.selected_concept.id == "matrix":
            AnimationEngine.draw_matrix_transformation(self.canvas, cx, cy, self.animation_time)
        elif self.selected_concept.id == "pendulum":
            AnimationEngine.draw_pendulum(self.canvas, cx, cy, self.animation_time, self.pendulum_length.get())
        elif self.selected_concept.id == "wave":
            AnimationEngine.draw_wave(self.canvas, cx, cy, width, self.animation_time, self.wave_amplitude.get())
        elif self.selected_concept.id == "atomic":
            AnimationEngine.draw_atomic_structure(self.canvas, cx, cy, self.animation_time)
        elif self.selected_concept.id == "circuit":
            AnimationEngine.draw_circuit_simulation(self.canvas, cx, cy, self.animation_time, self.circuit_voltage.get())
        elif self.selected_concept.id == "beam":
            AnimationEngine.draw_beam_deflection(self.canvas, cx, cy, self.animation_time, self.beam_load.get())
        elif self.selected_concept.id == "heat":
            AnimationEngine.draw_heat_transfer(self.canvas, cx, cy, self.animation_time, self.heat_temp_diff.get())
        
        self.animation_time += 0.02 * self.animation_speed_var.get()
        self.animation_id = self.root.after(30, self._animate)
    
    def _stop_animation(self) -> None:
        """Stop animation loop"""
        self.animation_active = False
        if self.animation_id:
            self.root.after_cancel(self.animation_id)
            self.animation_id = None


# ===================== Application Entry Point =====================

def main():
    """Application entry point"""
    try:
        root = tk.Tk()
        app = ConceptVisualizerApp(root)
        root.mainloop()
    except Exception as e:
        messagebox.showerror("Application Error", f"An error occurred: {str(e)}")
        raise


if __name__ == "__main__":
    main()