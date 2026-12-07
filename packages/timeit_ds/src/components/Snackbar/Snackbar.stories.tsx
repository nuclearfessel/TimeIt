import type { Meta, StoryObj } from '@storybook/react-vite';
import { Snackbar } from './Snackbar';

const meta = {
  title: 'Components/Snackbar',
  component: Snackbar,
  tags: ['autodocs'],
} satisfies Meta<typeof Snackbar>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
